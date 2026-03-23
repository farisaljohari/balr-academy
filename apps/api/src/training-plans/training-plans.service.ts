import {
  Injectable,
  Logger,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Between, In } from 'typeorm';
import { TrainingPlanEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan.entity';
import { TrainingPlanDayEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan-day.entity';
import { PlanEventEntity } from '../../libs/common/src/modules/training-plan/entities/plan-event.entity';
import { SessionPlanEntity } from '../../libs/common/src/modules/session-plan/entities/session-plan.entity';
import { SessionDrillEntity } from '../../libs/common/src/modules/session-plan/entities/session-drill.entity';
import { DrillSessionEntity } from '../../libs/common/src/modules/drill-session/entities/drill-session.entity';
import { UserProgressEntity } from '../../libs/common/src/modules/user-progress/entities/user-progress.entity';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { CreateTrainingPlanDto } from '../../libs/common/src/modules/training-plan/dtos/create-training-plan.dto';
import { UpdateTrainingPlanDto } from '../../libs/common/src/modules/training-plan/dtos/update-training-plan.dto';
import { CreatePlanEventDto } from '../../libs/common/src/modules/training-plan/dtos/create-plan-event.dto';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class TrainingPlansService {
  private readonly logger = new Logger(TrainingPlansService.name);

  constructor(
    @InjectRepository(TrainingPlanEntity)
    private readonly trainingPlanRepository: Repository<TrainingPlanEntity>,
    @InjectRepository(TrainingPlanDayEntity)
    private readonly trainingPlanDayRepository: Repository<TrainingPlanDayEntity>,
    @InjectRepository(PlanEventEntity)
    private readonly planEventRepository: Repository<PlanEventEntity>,
    @InjectRepository(SessionPlanEntity)
    private readonly sessionPlanRepository: Repository<SessionPlanEntity>,
    @InjectRepository(SessionDrillEntity)
    private readonly sessionDrillRepository: Repository<SessionDrillEntity>,
    @InjectRepository(DrillSessionEntity)
    private readonly drillSessionRepository: Repository<DrillSessionEntity>,
    @InjectRepository(UserProgressEntity)
    private readonly userProgressRepository: Repository<UserProgressEntity>,
    @InjectRepository(UserEntity)
    private readonly userRepository: Repository<UserEntity>,
    private readonly notificationsService: NotificationsService,
  ) {}

  /**
   * Create a training plan and auto-generate training days with sessions.
   */
  async createTrainingPlan(
    userId: string,
    createDto: CreateTrainingPlanDto,
  ): Promise<any> {
    // Check if user already has an active plan
    const existingPlan = await this.trainingPlanRepository.findOne({
      where: { userId, status: 'active' },
    });
    if (existingPlan) {
      throw new BadRequestException(
        'You already have an active plan. Delete it before creating a new one.',
      );
    }

    // Validate preferred days count matches daysPerWeek
    if (createDto.preferredDays.length !== createDto.daysPerWeek) {
      throw new BadRequestException(
        `Number of preferred days (${createDto.preferredDays.length}) must match days per week (${createDto.daysPerWeek}).`,
      );
    }

    // Pre-check: ensure sessions exist for this level before creating the plan
    const completedSessionIds = await this.getCompletedSessionIds(userId, createDto.level);
    const sessions = await this.getSessionsWithContinuity(createDto.level, completedSessionIds);

    if (sessions.length === 0) {
      throw new BadRequestException(
        `No ${createDto.level.toLowerCase()} sessions are available right now. Please try again later.`,
      );
    }

    // Calculate start and end dates
    const startDate = createDto.startDate
      ? new Date(createDto.startDate)
      : this.getTomorrow();
    const endDate = new Date(startDate);
    endDate.setDate(endDate.getDate() + createDto.durationDays - 1);

    // Create the plan
    const plan = this.trainingPlanRepository.create({
      userId,
      durationDays: createDto.durationDays,
      daysPerWeek: createDto.daysPerWeek,
      preferredDays: createDto.preferredDays,
      level: createDto.level,
      startDate,
      endDate,
      status: 'active',
    });
    const savedPlan = await this.trainingPlanRepository.save(plan);

    // Generate training days with session continuity
    await this.generateTrainingDays(savedPlan, { sessions });

    // Immediately generate notifications for upcoming days (today/tomorrow)
    // instead of waiting for the next scheduler cron run
    this.generateImmediateNotifications(savedPlan.uuid, userId).catch((err) => {
      this.logger.error('Failed to generate immediate notifications:', err);
    });

    return this.getTrainingPlanById(savedPlan.uuid, userId);
  }

  /**
   * Core algorithm: distribute sessions across preferred training days.
   */
  private async generateTrainingDays(
    plan: TrainingPlanEntity,
    options?: {
      sessions?: SessionPlanEntity[];
      startDayOrder?: number;
      startDate?: Date;
      endDate?: Date;
    },
  ): Promise<void> {
    const sessions = options?.sessions ?? await this.sessionPlanRepository.find({
      where: { level: plan.level },
      order: { createdAt: 'ASC' },
    });

    if (sessions.length === 0) {
      throw new BadRequestException(
        `No ${plan.level.toLowerCase()} sessions are available right now. Please try again later.`,
      );
    }

    const startDate = options?.startDate ?? plan.startDate;
    const endDate = options?.endDate ?? plan.endDate;
    const startDayOrder = options?.startDayOrder ?? 1;

    // Build list of training dates based on preferred days
    const trainingDates = this.buildTrainingDates(
      startDate,
      endDate,
      plan.preferredDays,
    );

    // Assign sessions to dates, cycling through if needed
    const planDays: Partial<TrainingPlanDayEntity>[] = trainingDates.map(
      (date, index) => ({
        planId: plan.uuid,
        sessionId: sessions[index % sessions.length].uuid,
        date,
        dayOrder: startDayOrder + index,
        isCompleted: false,
      }),
    );

    // Bulk insert
    if (planDays.length > 0) {
      await this.trainingPlanDayRepository.save(
        planDays.map((day) => this.trainingPlanDayRepository.create(day)),
      );
    }
  }

  /**
   * Build an array of dates that match the user's preferred weekdays
   * within the plan's date range.
   */
  private buildTrainingDates(
    startDate: Date,
    endDate: Date,
    preferredDays: string[],
  ): Date[] {
    const dayNameMap: Record<string, number> = {
      Sunday: 0,
      Monday: 1,
      Tuesday: 2,
      Wednesday: 3,
      Thursday: 4,
      Friday: 5,
      Saturday: 6,
    };

    const preferredDayNumbers = preferredDays.map((d) => dayNameMap[d]);
    const dates: Date[] = [];
    const current = new Date(startDate);

    while (current <= endDate) {
      if (preferredDayNumbers.includes(current.getDay())) {
        dates.push(new Date(current));
      }
      current.setDate(current.getDate() + 1);
    }

    return dates;
  }

  private getTomorrow(): Date {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    tomorrow.setHours(0, 0, 0, 0);
    return tomorrow;
  }

  /**
   * Generate notifications immediately for today/tomorrow's training days and events
   * of a specific plan, instead of waiting for the scheduler cron.
   */
  private async generateImmediateNotifications(
    planId: string,
    userId: string,
  ): Promise<void> {
    const reminderTime =
      (await this.notificationsService.getSetting('default_reminder_time')) ||
      '08:00';
    const timezone =
      (await this.notificationsService.getSetting('notification_timezone')) ||
      'America/Denver';

    // Check user notification preferences
    const user = await this.userRepository.findOne({ where: { uuid: userId } });

    // Build date strings for today through the next 3 days to cover
    // plans that start tomorrow or the day after
    const dates: string[] = [];
    for (let i = 0; i <= 3; i++) {
      const d = new Date();
      d.setDate(d.getDate() + i);
      dates.push(d.toLocaleDateString('en-CA', { timeZone: timezone }));
    }

    // Training days within the next 3 days (only if user has training reminders enabled)
    if (!user || user.notifyTrainingReminders !== false) {
      const days = await this.trainingPlanDayRepository
        .createQueryBuilder('day')
        .leftJoin('day.session', 'session')
        .addSelect(['session.name'])
        .where('day.planId = :planId', { planId })
        .andWhere('day.date IN (:...dates)', { dates })
        .andWhere('day.isCompleted = false')
        .getMany();

      for (const day of days) {
        const dayDateStr = new Date(day.date).toISOString().split('T')[0];
        const scheduledAt = this.buildScheduledDate(dayDateStr, reminderTime, timezone);
        const sessionName = day.session?.name || 'Training';

        await this.notificationsService.createNotification({
          userId,
          type: 'training_day_reminder',
          title: 'Training Reminder',
          body: `You have a "${sessionName}" session scheduled for today. Let's go!`,
          referenceType: 'training_plan_day',
          referenceId: day.uuid,
          scheduledAt,
        });
      }
    }

    // Events within the next 3 days (only if user has event reminders enabled)
    if (!user || user.notifyEventReminders !== false) {
      const events = await this.planEventRepository
        .createQueryBuilder('event')
        .where('event.userId = :userId', { userId })
        .andWhere('event.planId = :planId', { planId })
        .andWhere('event.date IN (:...dates)', { dates })
        .getMany();

      for (const event of events) {
        const scheduledAt = this.buildScheduledDate(new Date(event.date).toISOString().split('T')[0], reminderTime, timezone);

        await this.notificationsService.createNotification({
          userId,
          type: 'event_reminder',
          title: 'Event Reminder',
          body: `You have "${event.title}" scheduled for today.`,
          referenceType: 'plan_event',
          referenceId: event.uuid,
          scheduledAt,
        });
      }
    }
  }

  private buildScheduledDate(
    dateStr: string,
    timeStr: string,
    timezone: string,
  ): Date {
    const approxUtc = new Date(`${dateStr}T${timeStr}:00Z`);
    const utcStr = approxUtc.toLocaleString('en-US', { timeZone: 'UTC' });
    const tzStr = approxUtc.toLocaleString('en-US', { timeZone: timezone });
    const offsetMs = new Date(tzStr).getTime() - new Date(utcStr).getTime();
    return new Date(approxUtc.getTime() - offsetMs);
  }

  /**
   * Collect all unique sessionIds that the user has completed across ALL plans.
   */
  private async getCompletedSessionIds(
    userId: string,
    level: string,
  ): Promise<string[]> {
    const plans = await this.trainingPlanRepository.find({
      where: { userId, level },
      select: { uuid: true },
    });

    if (plans.length === 0) return [];

    const planIds = plans.map((p) => p.uuid);
    const completedDays = await this.trainingPlanDayRepository.find({
      where: {
        planId: In(planIds),
        isCompleted: true,
      },
      select: { sessionId: true },
    });

    return [...new Set(completedDays.map((d) => d.sessionId).filter(Boolean))];
  }

  /**
   * Get an ordered session list that prioritizes sessions the user hasn't completed.
   * If all sessions have been completed, returns the full list (cycling restarts).
   */
  private async getSessionsWithContinuity(
    level: string,
    completedSessionIds: string[],
  ): Promise<SessionPlanEntity[]> {
    const allSessions = await this.sessionPlanRepository.find({
      where: { level },
      order: { createdAt: 'ASC' },
    });

    if (allSessions.length === 0) {
      throw new BadRequestException(
        `No sessions available for level "${level}". Please ask admin to create sessions first.`,
      );
    }

    const completedSet = new Set(completedSessionIds);
    const uncompleted = allSessions.filter((s) => !completedSet.has(s.uuid));
    const completed = allSessions.filter((s) => completedSet.has(s.uuid));

    // If ALL sessions completed, return full list (restart from beginning)
    if (uncompleted.length === 0) {
      return allSessions;
    }

    // Uncompleted first, then completed (for cycling if plan has more days than uncompleted)
    return [...uncompleted, ...completed];
  }

  /**
   * Get user's active training plan with all days and events.
   */
  async getActivePlan(userId: string): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { userId, status: 'active' },
    });

    if (!plan) {
      return null;
    }

    return this.getTrainingPlanById(plan.uuid, userId);
  }

  /**
   * Get a training plan by ID with all days (including session info) and events.
   */
  async getTrainingPlanById(planId: string, userId: string): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId },
    });

    if (!plan) {
      throw new NotFoundException(`Training plan with ID ${planId} not found`);
    }

    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      relations: ['session'],
      order: { dayOrder: 'ASC' },
    });

    const events = await this.planEventRepository.find({
      where: { userId, planId },
      order: { date: 'ASC' },
    });

    // Count completed days for progress
    const completedDays = days.filter((d) => d.isCompleted).length;

    return {
      ...plan,
      days,
      events,
      progress: {
        totalDays: days.length,
        completedDays,
        percentage: days.length > 0
          ? Math.round((completedDays / days.length) * 100)
          : 0,
      },
    };
  }

  /**
   * Get calendar data for a specific month.
   */
  async getCalendarMonth(
    planId: string,
    userId: string,
    month: string, // e.g. '2026-02'
  ): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId },
    });

    if (!plan) {
      throw new NotFoundException(`Training plan with ID ${planId} not found`);
    }

    // Parse month to get date range
    const [year, monthNum] = month.split('-').map(Number);
    const monthStart = new Date(year, monthNum - 1, 1);
    const monthEnd = new Date(year, monthNum, 0); // last day of month

    const days = await this.trainingPlanDayRepository.find({
      where: {
        planId,
        date: Between(monthStart, monthEnd),
      },
      relations: ['session'],
      order: { date: 'ASC' },
    });

    const events = await this.planEventRepository.find({
      where: {
        userId,
        date: Between(monthStart, monthEnd),
      },
      order: { date: 'ASC' },
    });

    return { days, events };
  }

  /**
   * Mark a training day as completed.
   */
  async markDayComplete(
    planId: string,
    dayId: string,
    userId: string,
  ): Promise<TrainingPlanDayEntity> {
    const day = await this.trainingPlanDayRepository.findOne({
      where: { uuid: dayId, planId },
    });

    if (!day) {
      throw new NotFoundException(`Training day with ID ${dayId} not found`);
    }

    day.isCompleted = true;
    day.completedAt = new Date();
    const savedDay = await this.trainingPlanDayRepository.save(day);

    // Check if all days are completed → mark plan as completed
    const allDays = await this.trainingPlanDayRepository.find({
      where: { planId },
    });
    const allCompleted = allDays.every((d) => d.isCompleted);
    if (allCompleted) {
      await this.trainingPlanRepository.update(planId, {
        status: 'completed',
      } as any);
    }

    return savedDay;
  }

  /**
   * Swap session on a training day with another same-level session.
   */
  async swapDaySession(
    planId: string,
    dayId: string,
    newSessionId: string,
  ): Promise<TrainingPlanDayEntity> {
    const day = await this.trainingPlanDayRepository.findOne({
      where: { uuid: dayId, planId },
    });

    if (!day) {
      throw new NotFoundException(`Training day with ID ${dayId} not found`);
    }

    // Verify the new session exists and is same level
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId },
    });
    const session = await this.sessionPlanRepository.findOne({
      where: { uuid: newSessionId, level: plan.level },
    });

    if (!session) {
      throw new BadRequestException(
        'Session not found or does not match plan level.',
      );
    }

    day.sessionId = newSessionId;
    return this.trainingPlanDayRepository.save(day);
  }

  /**
   * Delete a training plan and all its days.
   */
  async deleteTrainingPlan(planId: string, userId: string): Promise<void> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId, userId },
    });

    if (!plan) {
      throw new NotFoundException(`Training plan with ID ${planId} not found`);
    }

    // Cancel pending notifications for all days and events in this plan
    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    const events = await this.planEventRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    await this.notificationsService.cancelPendingByReference(
      'training_plan_day',
      days.map((d) => d.uuid),
    );
    await this.notificationsService.cancelPendingByReference(
      'plan_event',
      events.map((e) => e.uuid),
    );

    await this.trainingPlanDayRepository.delete({ planId });
    await this.planEventRepository.delete({ planId });
    await this.trainingPlanRepository.remove(plan);
  }

  /**
   * Cancel an active training plan (soft delete — preserves days for session continuity).
   */
  async cancelTrainingPlan(planId: string, userId: string): Promise<void> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId, userId, status: 'active' },
    });

    if (!plan) {
      throw new NotFoundException(`Active training plan with ID ${planId} not found`);
    }

    // Cancel all pending notifications for this plan's days and events
    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    const events = await this.planEventRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    await this.notificationsService.cancelPendingByReference(
      'training_plan_day',
      days.map((d) => d.uuid),
    );
    await this.notificationsService.cancelPendingByReference(
      'plan_event',
      events.map((e) => e.uuid),
    );

    plan.status = 'cancelled';
    await this.trainingPlanRepository.save(plan);
  }

  /**
   * Dismiss a completed training plan (prevents it from showing again).
   */
  async dismissCompletedPlan(planId: string, userId: string): Promise<void> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId, userId, status: 'completed' },
    });

    if (!plan) {
      throw new NotFoundException(`Completed training plan with ID ${planId} not found`);
    }

    plan.status = 'dismissed';
    await this.trainingPlanRepository.save(plan);
  }

  /**
   * Edit an active training plan's schedule.
   * Keeps completed days + today, regenerates future days with session continuity.
   */
  async editTrainingPlan(
    planId: string,
    userId: string,
    updateDto: UpdateTrainingPlanDto,
  ): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId, userId, status: 'active' },
    });

    if (!plan) {
      throw new NotFoundException(`Active training plan with ID ${planId} not found`);
    }

    // Resolve new values (fall back to existing)
    const newDurationDays = updateDto.durationDays ?? plan.durationDays;
    const newDaysPerWeek = updateDto.daysPerWeek ?? plan.daysPerWeek;
    const newPreferredDays = updateDto.preferredDays ?? plan.preferredDays;

    // Validate preferred days count matches daysPerWeek
    if (newPreferredDays.length !== newDaysPerWeek) {
      throw new BadRequestException(
        `Number of preferred days (${newPreferredDays.length}) must match days per week (${newDaysPerWeek}).`,
      );
    }

    // Calculate new end date from original start date
    const newEndDate = new Date(plan.startDate);
    newEndDate.setDate(newEndDate.getDate() + newDurationDays - 1);

    // Get today (midnight)
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    // Prevent shortening the plan to end before today
    if (newEndDate < today) {
      const startNormalized = new Date(plan.startDate);
      const daysElapsed = Math.ceil(
        (today.getTime() - new Date(startNormalized.getFullYear(), startNormalized.getMonth(), startNormalized.getDate()).getTime())
        / (1000 * 60 * 60 * 24),
      );
      throw new BadRequestException(
        `Cannot set duration to ${newDurationDays} days. The plan started ${daysElapsed} days ago — duration must be at least ${daysElapsed + 1} days.`,
      );
    }

    // Fetch all existing days
    const allDays = await this.trainingPlanDayRepository.find({
      where: { planId },
      order: { dayOrder: 'ASC' },
    });

    // Determine "kept" days: all past days (completed or missed) + today's day
    // Only future incomplete days are deleted and regenerated
    const keptDays = allDays.filter((d) => {
      if (d.isCompleted) return true;
      const dayDate = new Date(d.date);
      const dayDateNormalized = new Date(dayDate.getFullYear(), dayDate.getMonth(), dayDate.getDate());
      if (dayDateNormalized.getTime() <= today.getTime()) return true;
      return false;
    });

    // Delete all non-kept days
    const keptDayIds = new Set(keptDays.map((d) => d.uuid));
    const daysToDelete = allDays.filter((d) => !keptDayIds.has(d.uuid));
    if (daysToDelete.length > 0) {
      // Cancel pending notifications for days being deleted
      await this.notificationsService.cancelPendingByReference(
        'training_plan_day',
        daysToDelete.map((d) => d.uuid),
      );
      await this.trainingPlanDayRepository.delete(
        daysToDelete.map((d) => d.uuid),
      );
    }

    // New days start from tomorrow
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    // Update plan metadata
    plan.durationDays = newDurationDays;
    plan.daysPerWeek = newDaysPerWeek;
    plan.preferredDays = newPreferredDays;
    plan.endDate = newEndDate;
    await this.trainingPlanRepository.save(plan);

    // Generate new future days only if there's a future window
    if (tomorrow <= newEndDate) {
      const completedSessionIds = await this.getCompletedSessionIds(userId, plan.level);
      const sessions = await this.getSessionsWithContinuity(plan.level, completedSessionIds);

      const maxKeptDayOrder = keptDays.length > 0
        ? Math.max(...keptDays.map((d) => d.dayOrder))
        : 0;

      await this.generateTrainingDays(plan, {
        sessions,
        startDayOrder: maxKeptDayOrder + 1,
        startDate: tomorrow,
        endDate: newEndDate,
      });
    }

    // Immediately generate notifications for upcoming days
    this.generateImmediateNotifications(planId, userId).catch((err) => {
      this.logger.error('Failed to generate immediate notifications:', err);
    });

    return this.getTrainingPlanById(planId, userId);
  }

  /**
   * Add a custom event to the calendar.
   */
  async addEvent(
    userId: string,
    createDto: CreatePlanEventDto,
    planId?: string,
  ): Promise<PlanEventEntity> {
    // If no planId provided, try to get the active plan
    let resolvedPlanId = planId;
    if (!resolvedPlanId) {
      const activePlan = await this.trainingPlanRepository.findOne({
        where: { userId, status: 'active' },
      });
      resolvedPlanId = activePlan?.uuid || null;
    }

    const event = this.planEventRepository.create({
      userId,
      planId: resolvedPlanId,
      title: createDto.title,
      date: new Date(createDto.date),
      note: createDto.note || null,
      color: createDto.color || null,
    });

    const savedEvent = await this.planEventRepository.save(event);

    // Generate immediate notification for this event
    this.generateEventNotification(savedEvent, userId).catch((err) => {
      this.logger.error('Failed to generate event notification:', err);
    });

    return savedEvent;
  }

  private async generateEventNotification(
    event: PlanEventEntity,
    userId: string,
  ): Promise<void> {
    // Check user preference before creating event reminder
    const user = await this.userRepository.findOne({ where: { uuid: userId } });
    if (user && user.notifyEventReminders === false) return;

    const reminderTime =
      (await this.notificationsService.getSetting('default_reminder_time')) ||
      '08:00';
    const timezone =
      (await this.notificationsService.getSetting('notification_timezone')) ||
      'America/Denver';

    const eventDateStr = new Date(event.date).toISOString().split('T')[0];
    const scheduledAt = this.buildScheduledDate(
      eventDateStr,
      reminderTime,
      timezone,
    );

    await this.notificationsService.createNotification({
      userId,
      type: 'event_reminder',
      title: 'Event Reminder',
      body: `You have "${event.title}" scheduled for today.`,
      referenceType: 'plan_event',
      referenceId: event.uuid,
      scheduledAt,
    });
  }

  /**
   * Delete a custom event.
   */
  async deleteEvent(eventId: string, userId: string): Promise<void> {
    const event = await this.planEventRepository.findOne({
      where: { uuid: eventId, userId },
    });

    if (!event) {
      throw new NotFoundException(`Event with ID ${eventId} not found`);
    }

    // Cancel pending notification for this event
    await this.notificationsService.cancelPendingByReference(
      'plan_event',
      [event.uuid],
    );

    await this.planEventRepository.remove(event);
  }

  /**
   * Update plan day drill completion progress.
   * Adds drillId to completedDrillIds and auto-completes the day when all drills are done.
   */
  async updatePlanDayDrillProgress(
    planId: string,
    dayId: string,
    drillId: string,
  ): Promise<TrainingPlanDayEntity> {
    const day = await this.trainingPlanDayRepository.findOne({
      where: { uuid: dayId, planId },
    });

    if (!day) {
      throw new NotFoundException(`Training day with ID ${dayId} not found`);
    }

    // Add drill to completedDrillIds
    if (!day.completedDrillIds) {
      day.completedDrillIds = [];
    }
    if (!day.completedDrillIds.includes(drillId)) {
      day.completedDrillIds.push(drillId);
    }

    // Check if all drills in the session are completed
    if (day.sessionId) {
      const sessionDrills = await this.sessionDrillRepository.find({
        where: { sessionId: day.sessionId },
      });
      const allDrillIds = sessionDrills.map((d) => d.drillId);
      const allCompleted = allDrillIds.every((id) =>
        day.completedDrillIds.includes(id),
      );

      if (allCompleted) {
        day.isCompleted = true;
        day.completedAt = new Date();

        // Cancel the pending notification for this completed day
        await this.notificationsService.cancelPendingByReference(
          'training_plan_day',
          [day.uuid],
        );

        // Check if all days in the plan are completed → mark plan as completed
        const savedDay = await this.trainingPlanDayRepository.save(day);
        const allDays = await this.trainingPlanDayRepository.find({
          where: { planId },
        });
        const allDaysCompleted = allDays.every((d) => d.isCompleted);
        if (allDaysCompleted) {
          await this.trainingPlanRepository.update(planId, {
            status: 'completed',
          } as any);
        }
        return savedDay;
      }
    }

    return this.trainingPlanDayRepository.save(day);
  }

  // ─── Plan completion ───

  /**
   * Finalize an active plan (mark as completed).
   * Called by mobile when the plan's end date has passed.
   */
  async finalizePlan(planId: string, userId: string): Promise<TrainingPlanEntity> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId, userId, status: 'active' },
    });

    if (!plan) {
      throw new NotFoundException(`Active training plan with ID ${planId} not found`);
    }

    // Cancel all remaining pending notifications for this plan
    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    const events = await this.planEventRepository.find({
      where: { planId },
      select: ['uuid'],
    });
    await this.notificationsService.cancelPendingByReference(
      'training_plan_day',
      days.map((d) => d.uuid),
    );
    await this.notificationsService.cancelPendingByReference(
      'plan_event',
      events.map((e) => e.uuid),
    );

    plan.status = 'completed';
    return this.trainingPlanRepository.save(plan);
  }

  /**
   * Get the most recently completed plan for a user.
   */
  async getLastCompletedPlan(userId: string): Promise<TrainingPlanEntity | null> {
    return this.trainingPlanRepository.findOne({
      where: { userId, status: 'completed' },
      order: { updatedAt: 'DESC' },
    });
  }

  /**
   * Get aggregated summary for a completed plan.
   */
  async getPlanSummary(planId: string, userId: string): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId },
    });

    if (!plan) {
      throw new NotFoundException(`Training plan with ID ${planId} not found`);
    }

    // Fetch all plan days with session info
    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      relations: ['session'],
      order: { dayOrder: 'ASC' },
    });

    const completedDays = days.filter((d) => d.isCompleted).length;
    const now = new Date();

    // Missed days: not completed AND scheduled date is in the past
    const missedDays = days
      .filter((d) => !d.isCompleted && new Date(d.date) < now)
      .map((d) => ({
        dayOrder: d.dayOrder,
        date: d.date,
        sessionName: (d as any).session?.name || 'Training Session',
      }));

    // Fetch all drill sessions linked to this plan's days
    const dayUuids = days.map((d) => d.uuid);
    let drillSessions: DrillSessionEntity[] = [];
    if (dayUuids.length > 0) {
      drillSessions = await this.drillSessionRepository.find({
        where: { planDayId: In(dayUuids) },
      });
    }

    // Aggregate performance metrics
    const totalPointsEarned = drillSessions.reduce((sum, s) => sum + (s.totalScore || 0), 0);
    const totalDrillsCompleted = drillSessions.length;
    const avgSuccessRate = totalDrillsCompleted > 0
      ? Math.round((drillSessions.reduce((sum, s) => sum + (s.successRate || 0), 0) / totalDrillsCompleted) * 10) / 10
      : 0;
    const bestStreak = drillSessions.reduce((max, s) => Math.max(max, s.bestStreak || 0), 0);
    const totalWorkoutTimeSeconds = drillSessions.reduce((sum, s) => sum + (s.totalWorkoutTime || 0), 0);
    const perfectDrillsCount = drillSessions.filter((s) => s.successRate === 100).length;
    const totalRepsCompleted = drillSessions.reduce((sum, s) => sum + (s.repsCompleted || 0), 0);
    const totalCorrectReps = drillSessions.reduce((sum, s) => {
      if (s.repResults && Array.isArray(s.repResults)) {
        return sum + s.repResults.filter((r) => r.completedCorrectly).length;
      }
      return sum;
    }, 0);

    // Before vs after progression
    const userProgress = await this.userProgressRepository.findOne({
      where: { userId },
    });

    const pointsAfter = userProgress?.totalPoints || 0;
    const pointsBefore = pointsAfter - totalPointsEarned;
    const levelAfter = userProgress?.currentLevel || 1;
    const levelBefore = Math.floor(Math.max(0, pointsBefore) / 2000) + 1;

    return {
      plan: {
        uuid: plan.uuid,
        level: plan.level,
        durationDays: plan.durationDays,
        daysPerWeek: plan.daysPerWeek,
        startDate: plan.startDate,
        endDate: plan.endDate,
      },
      completion: {
        totalDays: days.length,
        completedDays,
        completionPercentage: days.length > 0
          ? Math.round((completedDays / days.length) * 100)
          : 0,
        missedDays,
      },
      performance: {
        totalPointsEarned,
        totalDrillsCompleted,
        avgSuccessRate,
        bestStreak,
        totalWorkoutTimeSeconds,
        perfectDrillsCount,
        totalRepsCompleted,
        totalCorrectReps,
      },
      progression: {
        pointsBefore: Math.max(0, pointsBefore),
        pointsAfter,
        levelBefore,
        levelAfter,
        levelsGained: levelAfter - levelBefore,
      },
    };
  }

  // ─── Admin endpoints ───

  /**
   * List all training plans (admin view) with user info and progress.
   */
  async getAllPlansAdmin(): Promise<any[]> {
    const plans = await this.trainingPlanRepository.find({
      order: { createdAt: 'DESC' },
    });

    // Batch-fetch users for all plans
    const userIds = [...new Set(plans.map((p) => p.userId))];
    const users = userIds.length > 0
      ? await this.userRepository.find({
          where: { uuid: In(userIds) },
          select: { uuid: true, email: true, fullName: true },
        })
      : [];
    const userMap = new Map(users.map((u) => [u.uuid, u]));

    return Promise.all(
      plans.map(async (plan) => {
        const days = await this.trainingPlanDayRepository.find({
          where: { planId: plan.uuid },
        });
        const completedDays = days.filter((d) => d.isCompleted).length;
        const user = userMap.get(plan.userId);

        return {
          ...plan,
          user: user
            ? { email: user.email, fullName: user.fullName }
            : null,
          progress: {
            totalDays: days.length,
            completedDays,
            percentage: days.length > 0
              ? Math.round((completedDays / days.length) * 100)
              : 0,
          },
        };
      }),
    );
  }

  /**
   * Get full plan detail for admin.
   */
  async getPlanDetailAdmin(planId: string): Promise<any> {
    const plan = await this.trainingPlanRepository.findOne({
      where: { uuid: planId },
    });

    if (!plan) {
      throw new NotFoundException(`Training plan with ID ${planId} not found`);
    }

    const days = await this.trainingPlanDayRepository.find({
      where: { planId },
      relations: ['session'],
      order: { dayOrder: 'ASC' },
    });

    const events = await this.planEventRepository.find({
      where: { planId },
      order: { date: 'ASC' },
    });

    const completedDays = days.filter((d) => d.isCompleted).length;

    const user = await this.userRepository.findOne({
      where: { uuid: plan.userId },
      select: { uuid: true, email: true, fullName: true },
    });

    return {
      ...plan,
      user: user
        ? { email: user.email, fullName: user.fullName }
        : null,
      days,
      events,
      progress: {
        totalDays: days.length,
        completedDays,
        percentage: days.length > 0
          ? Math.round((completedDays / days.length) * 100)
          : 0,
      },
    };
  }
}
