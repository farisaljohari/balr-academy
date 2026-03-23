import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { TrainingPlanDayEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan-day.entity';
import { TrainingPlanEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan.entity';
import { PlanEventEntity } from '../../libs/common/src/modules/training-plan/entities/plan-event.entity';
import { NotificationEntity } from '../../libs/common/src/modules/notification/entities/notification.entity';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { NotificationsService } from './notifications.service';
import { MotivationNotificationService } from './motivation-notification.service';

@Injectable()
export class NotificationSchedulerService implements OnModuleInit {
  private readonly logger = new Logger(NotificationSchedulerService.name);

  constructor(
    @InjectRepository(TrainingPlanDayEntity)
    private readonly planDayRepo: Repository<TrainingPlanDayEntity>,
    @InjectRepository(TrainingPlanEntity)
    private readonly planRepo: Repository<TrainingPlanEntity>,
    @InjectRepository(PlanEventEntity)
    private readonly planEventRepo: Repository<PlanEventEntity>,
    @InjectRepository(NotificationEntity)
    private readonly notificationRepo: Repository<NotificationEntity>,
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
    private readonly notificationsService: NotificationsService,
    private readonly motivationService: MotivationNotificationService,
  ) {}

  async onModuleInit() {
    try {
      // Seed defaults on startup
      await this.motivationService.seedDefaultContent();
      // Run on startup to catch up any missed daily reminders (e.g. after deploy)
      // Daily reminders are idempotent (referenceType/referenceId dedup prevents duplicates)
      await this.generateDailyReminders();
      // Dispatch any pending notifications that were scheduled before the restart
      await this.dispatchNotifications();
      // NOTE: We intentionally do NOT run generateMotivationNotifications() on startup.
      // Motivation notifications are not idempotent — running on every deploy would
      // blast users with notifications on each server restart.
      // They only run on the hourly cron schedule.
    } catch (error) {
      this.logger.error(
        `Failed during notification startup: ${error.message}`,
        error.stack,
      );
    }
  }

  /**
   * Runs daily at midnight AND on server startup - generates notification rows
   * for today and tomorrow. This covers missed cron runs (e.g. during deploys).
   * Duplicate notifications are prevented by the existing check in each generator.
   */
  @Cron('0 */6 * * *') // Every 6 hours to cover all timezones reliably
  async generateDailyReminders() {
    const autoEnabled =
      await this.notificationsService.getSetting('auto_reminders_enabled');

    // Only skip if explicitly disabled — default is enabled
    if (autoEnabled === 'false') {
      this.logger.debug('Auto-reminders disabled, skipping generation');
      return;
    }

    const reminderTime =
      (await this.notificationsService.getSetting('default_reminder_time')) ||
      '08:00';

    const timezone =
      (await this.notificationsService.getSetting('notification_timezone')) ||
      'America/Denver';

    // Calculate "today" and "tomorrow" in the configured timezone (not UTC)
    const nowInTz = new Date().toLocaleDateString('en-CA', {
      timeZone: timezone,
    }); // 'en-CA' gives YYYY-MM-DD format
    const todayStr = nowInTz;
    const tomorrowDate = new Date();
    tomorrowDate.setDate(tomorrowDate.getDate() + 1);
    const tomorrowStr = tomorrowDate.toLocaleDateString('en-CA', {
      timeZone: timezone,
    });

    const dates = [todayStr, tomorrowStr];

    let generated = 0;

    for (const dateStr of dates) {
      this.logger.log(
        `Generating reminders for ${dateStr} at ${reminderTime} (${timezone})`,
      );

      // 1. Training day reminders
      generated += await this.generateTrainingDayReminders(
        dateStr,
        reminderTime,
        timezone,
      );

      // 2. Plan event reminders
      generated += await this.generateEventReminders(
        dateStr,
        reminderTime,
        timezone,
      );
    }

    this.logger.log(`Generated ${generated} notification reminders`);
  }

  private async generateTrainingDayReminders(
    dateStr: string,
    reminderTime: string,
    timezone: string,
  ): Promise<number> {
    // Find all training days where the plan is active and day is not completed
    const days = await this.planDayRepo
      .createQueryBuilder('day')
      .innerJoin('day.plan', 'plan')
      .leftJoin('day.session', 'session')
      .addSelect(['plan.uuid', 'plan.userId', 'plan.status'])
      .addSelect(['session.name'])
      .where('day.date = :date', { date: dateStr })
      .andWhere('day.isCompleted = false')
      .andWhere('plan.status = :status', { status: 'active' })
      .getMany();

    this.logger.log(
      `Found ${days.length} active training days for ${dateStr}`,
    );

    let count = 0;

    for (const day of days) {
      // Check if notification already exists for this day
      const existing = await this.notificationRepo.findOne({
        where: {
          referenceType: 'training_plan_day',
          referenceId: day.uuid,
          type: 'training_day_reminder',
        },
      });

      if (existing) continue;

      // Check user preference
      const user = await this.userRepo.findOne({ where: { uuid: day.plan.userId } });
      if (user && user.notifyTrainingReminders === false) continue;

      const scheduledAt = this.buildScheduledDate(dateStr, reminderTime, timezone);
      const sessionName = day.session?.name || 'Training';

      await this.notificationsService.createNotification({
        userId: day.plan.userId,
        type: 'training_day_reminder',
        title: 'Training Reminder',
        body: `You have a "${sessionName}" session scheduled for today. Let's go!`,
        referenceType: 'training_plan_day',
        referenceId: day.uuid,
        scheduledAt,
      });

      count++;
    }

    return count;
  }

  private async generateEventReminders(
    dateStr: string,
    reminderTime: string,
    timezone: string,
  ): Promise<number> {
    const events = await this.planEventRepo
      .createQueryBuilder('event')
      .where('event.date = :date', { date: dateStr })
      .getMany();

    let count = 0;

    for (const event of events) {
      // Check if notification already exists for this event
      const existing = await this.notificationRepo.findOne({
        where: {
          referenceType: 'plan_event',
          referenceId: event.uuid,
          type: 'event_reminder',
        },
      });

      if (existing) continue;

      // Check user preference
      const user = await this.userRepo.findOne({ where: { uuid: event.userId } });
      if (user && user.notifyEventReminders === false) continue;

      const scheduledAt = this.buildScheduledDate(dateStr, reminderTime, timezone);

      await this.notificationsService.createNotification({
        userId: event.userId,
        type: 'event_reminder',
        title: 'Event Reminder',
        body: `You have "${event.title}" scheduled for today.`,
        referenceType: 'plan_event',
        referenceId: event.uuid,
        scheduledAt,
      });

      count++;
    }

    return count;
  }

  /**
   * Runs every 5 minutes - dispatches unsent notifications whose scheduled time has passed.
   */
  @Cron(CronExpression.EVERY_5_MINUTES)
  async dispatchNotifications() {
    const count =
      await this.notificationsService.dispatchPendingNotifications();
    if (count > 0) {
      this.logger.log(`Dispatched ${count} push notifications`);
    }
  }

  /**
   * Runs every hour - generates motivation notifications for inactive users
   * and periodic motivation notifications for all users.
   */
  @Cron('0 */1 * * *')
  async generateMotivationNotifications() {
    try {
      const count = await this.motivationService.generateMotivationNotifications();
      if (count > 0) {
        this.logger.log(`Generated ${count} motivation notifications`);
      }
    } catch (error) {
      this.logger.error(
        `Motivation notification generation failed: ${error.message}`,
        error.stack,
      );
    }
  }

  private buildScheduledDate(
    dateStr: string,
    timeStr: string,
    timezone: string,
  ): Date {
    // We want: "dateStr at timeStr in <timezone>" expressed as UTC.
    // Use the target date (as UTC) to calculate the correct timezone offset,
    // accounting for DST on that specific date.
    const approxUtc = new Date(`${dateStr}T${timeStr}:00Z`);
    const utcStr = approxUtc.toLocaleString('en-US', { timeZone: 'UTC' });
    const tzStr = approxUtc.toLocaleString('en-US', { timeZone: timezone });
    const offsetMs =
      new Date(tzStr).getTime() - new Date(utcStr).getTime();

    // Scheduled time in UTC = target time (as UTC) - timezone offset
    return new Date(approxUtc.getTime() - offsetMs);
  }
}
