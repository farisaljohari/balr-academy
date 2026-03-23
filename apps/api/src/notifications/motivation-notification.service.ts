import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { MotivationContentEntity } from '../../libs/common/src/modules/notification/entities/motivation-content.entity';
import { MotivationNotificationLogEntity } from '../../libs/common/src/modules/notification/entities/motivation-notification-log.entity';
import { DeviceTokenEntity } from '../../libs/common/src/modules/notification/entities/device-token.entity';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { NotificationsService } from './notifications.service';

@Injectable()
export class MotivationNotificationService {
  private readonly logger = new Logger(MotivationNotificationService.name);

  constructor(
    @InjectRepository(MotivationContentEntity)
    private readonly contentRepo: Repository<MotivationContentEntity>,
    @InjectRepository(MotivationNotificationLogEntity)
    private readonly logRepo: Repository<MotivationNotificationLogEntity>,
    @InjectRepository(DeviceTokenEntity)
    private readonly deviceTokenRepo: Repository<DeviceTokenEntity>,
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
    private readonly notificationsService: NotificationsService,
  ) {}

  // ─── Seed Default Content ───

  async seedDefaultContent(): Promise<void> {
    const existing = await this.contentRepo.count();
    if (existing > 0) return;

    const templates: Array<{ title: string; body: string; ruleType: string }> = [
      // Inactivity messages
      {
        title: 'We Miss You on the Pitch!',
        body: 'It\'s been a while since your last session. Great players never stop training — get back out there today!',
        ruleType: 'inactivity',
      },
      {
        title: 'Your Training Plan is Waiting',
        body: 'Consistency is what separates good from great. Open the app and pick up where you left off.',
        ruleType: 'inactivity',
      },
      {
        title: 'Don\'t Let Your Progress Slip',
        body: 'Every day off the ball is a day your competition gets ahead. Jump back into training now!',
        ruleType: 'inactivity',
      },
      {
        title: 'Time to Lace Up!',
        body: 'The best players train when no one is watching. Your next session is just a tap away.',
        ruleType: 'inactivity',
      },
      {
        title: 'Come Back Stronger',
        body: 'Rest is important, but so is getting back to work. Your goals won\'t chase themselves!',
        ruleType: 'inactivity',
      },
      // Periodic messages
      {
        title: 'Keep the Momentum Going!',
        body: 'You\'re building something special. Keep showing up every day and the results will follow.',
        ruleType: 'periodic',
      },
      {
        title: 'Train Like a Pro',
        body: 'Professional players train with purpose every single day. Make today\'s session count!',
        ruleType: 'periodic',
      },
      {
        title: 'Push Your Limits Today',
        body: 'Growth happens outside your comfort zone. Challenge yourself in today\'s training session.',
        ruleType: 'periodic',
      },
      {
        title: 'Champions Are Made in Training',
        body: 'Match day is the exam, but training is where you learn. Put in the work today!',
        ruleType: 'periodic',
      },
      {
        title: 'Stay Focused, Stay Sharp',
        body: 'Every touch, every drill, every rep brings you closer to your goals. Let\'s get to work!',
        ruleType: 'periodic',
      },
    ];

    for (const t of templates) {
      await this.contentRepo.save(
        new MotivationContentEntity({ title: t.title, body: t.body, ruleType: t.ruleType, isActive: true }),
      );
    }

    this.logger.log(`Seeded ${templates.length} default motivation content templates`);
  }

  // ─── Content CRUD ───

  async getMotivationContent(page: number = 1, limit: number = 20, ruleType?: string) {
    const where: Record<string, unknown> = {};
    if (ruleType) {
      where.ruleType = ruleType;
    }

    const [items, total] = await this.contentRepo.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return {
      items,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async createMotivationContent(title: string, body: string, ruleType: string): Promise<MotivationContentEntity> {
    return this.contentRepo.save(
      new MotivationContentEntity({ title, body, ruleType, isActive: true }),
    );
  }

  async updateMotivationContent(
    id: string,
    data: { title?: string; body?: string; ruleType?: string; isActive?: boolean },
  ): Promise<MotivationContentEntity> {
    const content = await this.contentRepo.findOne({ where: { uuid: id } });
    if (!content) {
      throw new NotFoundException('Motivation content not found');
    }

    if (data.title !== undefined) content.title = data.title;
    if (data.body !== undefined) content.body = data.body;
    if (data.ruleType !== undefined) content.ruleType = data.ruleType;
    if (data.isActive !== undefined) content.isActive = data.isActive;

    return this.contentRepo.save(content);
  }

  async deleteMotivationContent(id: string): Promise<void> {
    const content = await this.contentRepo.findOne({ where: { uuid: id } });
    if (!content) {
      throw new NotFoundException('Motivation content not found');
    }

    // Check if it was ever sent
    const logCount = await this.logRepo.count({ where: { contentId: id } });
    if (logCount > 0) {
      // Soft delete - deactivate
      content.isActive = false;
      await this.contentRepo.save(content);
    } else {
      // Hard delete - never sent
      await this.contentRepo.remove(content);
    }
  }

  // ─── Stats ───

  async getMotivationStats() {
    const totalContent = await this.contentRepo.count();
    const activeContent = await this.contentRepo.count({ where: { isActive: true } });
    const inactivityContent = await this.contentRepo.count({ where: { ruleType: 'inactivity', isActive: true } });
    const periodicContent = await this.contentRepo.count({ where: { ruleType: 'periodic', isActive: true } });
    const totalSent = await this.logRepo.count();
    const inactivitySent = await this.logRepo.count({ where: { ruleType: 'inactivity' } });
    const periodicSent = await this.logRepo.count({ where: { ruleType: 'periodic' } });

    return {
      totalContent,
      activeContent,
      inactivityContent,
      periodicContent,
      totalSent,
      inactivitySent,
      periodicSent,
    };
  }

  // ─── Sent History ───

  async getMotivationLogs(
    page: number = 1,
    limit: number = 20,
    ruleType?: string,
    userId?: string,
  ) {
    let query = this.logRepo
      .createQueryBuilder('log')
      .leftJoin('notification', 'n', 'n.uuid = log.notificationId')
      .leftJoin('motivation_content', 'mc', 'mc.uuid = log.contentId')
      .leftJoin('user', 'u', 'u.uuid = log.userId')
      .select([
        'log.uuid AS "uuid"',
        'log.userId AS "userId"',
        'log.contentId AS "contentId"',
        'log.ruleType AS "ruleType"',
        'log.notificationId AS "notificationId"',
        'log.createdAt AS "createdAt"',
        'u.full_name AS "userFullName"',
        'u.email AS "userEmail"',
        'mc.title AS "contentTitle"',
        'mc.body AS "contentBody"',
        'n.is_sent AS "isSent"',
        'n.sent_at AS "sentAt"',
        'n.is_cancelled AS "isCancelled"',
      ]);

    if (ruleType) {
      query = query.andWhere('log.ruleType = :ruleType', { ruleType });
    }
    if (userId) {
      query = query.andWhere('log.userId = :userId', { userId });
    }

    const total = await query.getCount();

    const items = await query
      .orderBy('log.createdAt', 'DESC')
      .offset((page - 1) * limit)
      .limit(limit)
      .getRawMany();

    return {
      items,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  // ─── Motivation Notification Generation ───

  async generateMotivationNotifications(): Promise<number> {
    const enabled = await this.notificationsService.getSetting('motivation_enabled');
    if (enabled !== 'true') {
      return 0;
    }

    const inactivityEnabled = await this.notificationsService.getSetting('motivation_inactivity_enabled');
    const inactivityDays = parseInt(
      (await this.notificationsService.getSetting('motivation_inactivity_days')) || '2',
      10,
    );
    const periodicEnabled = await this.notificationsService.getSetting('motivation_periodic_enabled');
    const periodicDays = parseInt(
      (await this.notificationsService.getSetting('motivation_periodic_days')) || '3',
      10,
    );

    // Get all unique user IDs with active device tokens
    const usersWithTokens = await this.deviceTokenRepo
      .createQueryBuilder('dt')
      .select('DISTINCT dt.userId', 'userId')
      .where('dt.isActive = :isActive', { isActive: true })
      .getRawMany();

    const userIds: string[] = usersWithTokens.map((r) => r.userId);
    if (userIds.length === 0) {
      return 0;
    }

    // Pre-check content availability once (avoid per-user DB queries)
    const hasInactivityContent = inactivityEnabled !== 'false'
      && (await this.contentRepo.count({ where: { ruleType: 'inactivity', isActive: true } })) > 0;
    const hasPeriodicContent = periodicEnabled !== 'false'
      && (await this.contentRepo.count({ where: { ruleType: 'periodic', isActive: true } })) > 0;

    if (!hasInactivityContent && !hasPeriodicContent) {
      this.logger.debug('No active motivation content for any enabled rule, skipping');
      return 0;
    }

    let generated = 0;
    const batchSize = 50;

    for (let i = 0; i < userIds.length; i += batchSize) {
      const batch = userIds.slice(i, i + batchSize);

      for (const userId of batch) {
        // Check user preference — skip if motivation notifications are disabled
        const user = await this.userRepo.findOne({ where: { uuid: userId } });
        if (user && user.notifyMotivation === false) continue;

        const lastAppOpen = await this.getLastAppOpen(userId);

        if (!lastAppOpen) {
          continue; // No activity data — skip this user entirely
        }

        const now = new Date();
        const daysSinceActive = (now.getTime() - lastAppOpen.getTime()) / (1000 * 60 * 60 * 24);
        const isInactive = daysSinceActive >= inactivityDays;

        if (isInactive) {
          // User is inactive — only send inactivity messages, never periodic
          if (hasInactivityContent) {
            const qualifies = await this.checkInactivityRule(userId, inactivityDays);
            if (qualifies) {
              const sent = await this.sendMotivationToUser(userId, 'inactivity');
              if (sent) generated++;
            }
          }
        } else {
          // User is active — only send periodic messages, never inactivity
          if (hasPeriodicContent) {
            const qualifies = await this.checkPeriodicRule(userId, periodicDays);
            if (qualifies) {
              const sent = await this.sendMotivationToUser(userId, 'periodic');
              if (sent) generated++;
            }
          }
        }
      }
    }

    return generated;
  }

  /**
   * Get the last time a user opened the app.
   * Uses device_token.updatedAt which is updated on every registerDeviceToken call.
   * The Flutter app calls registerDeviceToken on cold start + on every app resume
   * (throttled to max once per hour).
   */
  private async getLastAppOpen(userId: string): Promise<Date | null> {
    const result = await this.deviceTokenRepo
      .createQueryBuilder('dt')
      .select('MAX(dt.updatedAt)', 'lastActive')
      .where('dt.userId = :userId', { userId })
      .andWhere('dt.isActive = :isActive', { isActive: true })
      .getRawOne();

    return result?.lastActive ? new Date(result.lastActive) : null;
  }

  /**
   * Rate-limit check: was an inactivity message already sent to this user
   * within the last inactivityDays period?
   * NOTE: The activity/inactivity classification is done in the main loop.
   */
  private async checkInactivityRule(userId: string, inactivityDays: number): Promise<boolean> {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - inactivityDays);

    const recentLog = await this.logRepo
      .createQueryBuilder('log')
      .where('log.userId = :userId', { userId })
      .andWhere('log.ruleType = :ruleType', { ruleType: 'inactivity' })
      .andWhere('log.createdAt > :cutoff', { cutoff })
      .getOne();

    return !recentLog;
  }

  /**
   * Rate-limit check: was a periodic message already sent to this user
   * within the last periodicDays period?
   * NOTE: The activity/inactivity classification is done in the main loop.
   */
  private async checkPeriodicRule(userId: string, periodicDays: number): Promise<boolean> {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - periodicDays);

    const recentLog = await this.logRepo
      .createQueryBuilder('log')
      .where('log.userId = :userId', { userId })
      .andWhere('log.ruleType = :ruleType', { ruleType: 'periodic' })
      .andWhere('log.createdAt > :cutoff', { cutoff })
      .getOne();

    return !recentLog;
  }

  private async sendMotivationToUser(userId: string, ruleType: string): Promise<boolean> {
    try {
      // Get IDs of content already sent to this user for this rule type
      const sentContentIds = await this.logRepo
        .createQueryBuilder('log')
        .select('DISTINCT log.contentId', 'contentId')
        .where('log.userId = :userId', { userId })
        .andWhere('log.ruleType = :ruleType', { ruleType })
        .getRawMany();

      const excludeIds = sentContentIds.map((r) => r.contentId);

      // Pick a random active content for this rule type, excluding already sent ones
      let query = this.contentRepo
        .createQueryBuilder('mc')
        .where('mc.isActive = :isActive', { isActive: true })
        .andWhere('mc.ruleType = :ruleType', { ruleType });

      if (excludeIds.length > 0) {
        query = query.andWhere('mc.uuid NOT IN (:...excludeIds)', { excludeIds });
      }

      let content = await query.orderBy('RANDOM()').getOne();

      // If all content has been sent, reset and pick from full pool for this rule type
      if (!content) {
        content = await this.contentRepo
          .createQueryBuilder('mc')
          .where('mc.isActive = :isActive', { isActive: true })
          .andWhere('mc.ruleType = :ruleType', { ruleType })
          .orderBy('RANDOM()')
          .getOne();
      }

      if (!content) {
        return false;
      }

      // Create notification record (scheduled for immediate dispatch)
      const notification = await this.notificationsService.createNotification({
        userId,
        type: 'motivation',
        title: content.title,
        body: content.body,
        scheduledAt: new Date(),
      });

      // Create log entry
      await this.logRepo.save(
        new MotivationNotificationLogEntity({
          userId,
          contentId: content.uuid,
          ruleType,
          notificationId: notification?.uuid || null,
        }),
      );

      return true;
    } catch (error) {
      this.logger.error(
        `Failed to send motivation to user ${userId}: ${error.message}`,
        error.stack,
      );
      return false;
    }
  }
}
