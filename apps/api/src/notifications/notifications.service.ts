import { Injectable, Logger, OnModuleInit, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, LessThanOrEqual, In } from 'typeorm';
import * as admin from 'firebase-admin';
import { DeviceTokenEntity } from '../../libs/common/src/modules/notification/entities/device-token.entity';
import { NotificationEntity } from '../../libs/common/src/modules/notification/entities/notification.entity';
import { NotificationSettingEntity } from '../../libs/common/src/modules/notification/entities/notification-setting.entity';
import { TrainingPlanDayEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan-day.entity';
import { TrainingPlanEntity } from '../../libs/common/src/modules/training-plan/entities/training-plan.entity';
import { PlanEventEntity } from '../../libs/common/src/modules/training-plan/entities/plan-event.entity';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { getFirebaseApp } from '../config/firebase.config';
import { NotificationBannerService } from './notification-banner.service';
import { S3Service } from '../s3/s3.service';

@Injectable()
export class NotificationsService implements OnModuleInit {
  private readonly logger = new Logger(NotificationsService.name);
  private messaging: admin.messaging.Messaging;

  constructor(
    @InjectRepository(DeviceTokenEntity)
    private readonly deviceTokenRepo: Repository<DeviceTokenEntity>,
    @InjectRepository(NotificationEntity)
    private readonly notificationRepo: Repository<NotificationEntity>,
    @InjectRepository(NotificationSettingEntity)
    private readonly settingRepo: Repository<NotificationSettingEntity>,
    @InjectRepository(TrainingPlanDayEntity)
    private readonly planDayRepo: Repository<TrainingPlanDayEntity>,
    @InjectRepository(TrainingPlanEntity)
    private readonly planRepo: Repository<TrainingPlanEntity>,
    @InjectRepository(PlanEventEntity)
    private readonly planEventRepo: Repository<PlanEventEntity>,
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
    private readonly bannerService: NotificationBannerService,
    private readonly s3Service: S3Service,
  ) {}

  onModuleInit() {
    try {
      const app = getFirebaseApp();
      this.messaging = app.messaging();
      this.logger.log('Firebase Admin SDK initialized successfully');
    } catch (error) {
      this.logger.warn(
        'Firebase Admin SDK not initialized. Push notifications will be disabled.',
        error.message,
      );
    }
  }

  // ─── Device Token Management ───

  async registerDeviceToken(
    userId: string,
    token: string,
    platform: string,
  ): Promise<DeviceTokenEntity> {
    // Check if token already exists
    const existing = await this.deviceTokenRepo.findOne({ where: { token } });

    if (existing) {
      // Update ownership and reactivate
      existing.userId = userId;
      existing.platform = platform;
      existing.isActive = true;
      return this.deviceTokenRepo.save(existing);
    }

    return this.deviceTokenRepo.save(
      new DeviceTokenEntity({ userId, token, platform, isActive: true }),
    );
  }

  async unregisterDeviceToken(userId: string, token: string): Promise<void> {
    await this.deviceTokenRepo.update(
      { userId, token },
      { isActive: false },
    );
  }

  // ─── Notification CRUD ───

  async createNotification(params: {
    userId: string;
    type: string;
    title: string;
    body: string;
    referenceType?: string;
    referenceId?: string;
    scheduledAt: Date;
  }): Promise<NotificationEntity | null> {
    // Prevent duplicates: skip if a non-cancelled notification already exists
    // for the same reference
    if (params.referenceType && params.referenceId) {
      const existing = await this.notificationRepo.findOne({
        where: {
          referenceType: params.referenceType,
          referenceId: params.referenceId,
          type: params.type,
          isCancelled: false,
        },
      });
      if (existing) return existing;
    }

    return this.notificationRepo.save(
      new NotificationEntity({
        userId: params.userId,
        type: params.type,
        title: params.title,
        body: params.body,
        referenceType: params.referenceType || null,
        referenceId: params.referenceId || null,
        scheduledAt: params.scheduledAt,
        isRead: false,
        isSent: false,
      }),
    );
  }

  async getUserNotifications(
    userId: string,
    page: number = 1,
    limit: number = 20,
  ) {
    const [notifications, total] = await this.notificationRepo.findAndCount({
      where: { userId, isSent: true, isCancelled: false },
      order: { sentAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return {
      notifications,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getUnreadCount(userId: string): Promise<number> {
    return this.notificationRepo.count({
      where: { userId, isRead: false, isSent: true, isCancelled: false },
    });
  }

  async markAsRead(userId: string, notificationId: string): Promise<void> {
    await this.notificationRepo.update(
      { uuid: notificationId, userId },
      { isRead: true },
    );
  }

  async markAllAsRead(userId: string): Promise<void> {
    await this.notificationRepo.update(
      { userId, isRead: false },
      { isRead: true },
    );
  }

  // ─── Push Notification Sending ───

  private getNotificationLogoUrl(): string {
    const logoUrl = process.env.NOTIFICATION_LOGO_URL;
    if (logoUrl) return logoUrl;
    const cloudFrontDomain = process.env.CLOUDFRONT_DOMAIN;
    if (cloudFrontDomain) {
      return `https://${cloudFrontDomain}/drills/videos/balr-notification-logo.png`;
    }
    return '';
  }

  /**
   * Generate a premium 1200×628 notification banner and upload to S3/CloudFront.
   * Returns the publicly accessible URL for the banner image.
   */
  private async generateAndUploadBanner(
    title: string,
    body: string,
  ): Promise<string | null> {
    try {
      const bannerBuffer = await this.bannerService.generateBanner(title, body);

      // Verify size is under 250KB
      const sizeKB = bannerBuffer.length / 1024;
      if (sizeKB > 250) {
        this.logger.warn(
          `Banner size ${sizeKB.toFixed(1)}KB exceeds 250KB limit — falling back to logo`,
        );
        return null;
      }

      // Upload to S3 as a Multer-compatible file object
      const multerFile = {
        buffer: bannerBuffer,
        originalname: `notification-banner-${Date.now()}.png`,
        mimetype: 'image/png',
      } as Express.Multer.File;

      // Upload returns CloudFront URL, but CloudFront may not route to S3
      // So we extract the S3 key and build a direct S3 URL instead
      const cloudFrontUrl = await this.s3Service.uploadFile(multerFile, 'notifications/banners');

      // Extract the key from the returned URL (everything after the domain)
      const urlObj = new URL(cloudFrontUrl);
      const key = urlObj.pathname.substring(1); // Remove leading slash
      const url = this.s3Service.getDirectS3Url(key);

      this.logger.debug(
        `Banner generated and uploaded (${sizeKB.toFixed(1)}KB): ${url}`,
      );

      return url;
    } catch (error) {
      this.logger.warn(`Banner generation failed, falling back to logo: ${error.message}`);
      return null;
    }
  }

  async sendPushToUser(
    userId: string,
    title: string,
    body: string,
    data?: Record<string, string>,
  ): Promise<void> {
    if (!this.messaging) {
      this.logger.warn('Firebase messaging not initialized, skipping push');
      return;
    }

    const tokens = await this.deviceTokenRepo.find({
      where: { userId, isActive: true },
    });

    if (tokens.length === 0) {
      this.logger.debug(`No active device tokens for user ${userId}`);
      return;
    }

    const tokenStrings = tokens.map((t) => t.token);

    // Generate premium banner — falls back to static logo on failure
    const bannerUrl = await this.generateAndUploadBanner(title, body);
    const imageUrl = bannerUrl || this.getNotificationLogoUrl();

    try {
      const response = await this.messaging.sendEachForMulticast({
        tokens: tokenStrings,
        notification: {
          title,
          body,
          ...(imageUrl ? { imageUrl } : {}),
        },
        data: {
          ...(data || {}),
          ...(imageUrl ? { imageUrl } : {}),
        },
        apns: {
          headers: {
            'apns-priority': '10',
            'apns-push-type': 'alert',
            ...(data?.type ? { 'apns-collapse-id': `balr-${data.type}` } : {}),
          },
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
              'mutable-content': 1,
              'interruption-level': 'time-sensitive',
              'thread-id': data?.type === 'event_reminder' ? 'event-reminders' : 'training-reminders',
            },
          },
          fcmOptions: {
            ...(imageUrl ? { imageUrl } : {}),
          },
        },
        android: {
          priority: 'high',
          notification: {
            sound: 'default',
            channelId: 'balr_notifications',
            ...(imageUrl ? { imageUrl } : {}),
            color: '#000000',
          },
        },
      });

      // Deactivate failed tokens
      for (let i = 0; i < response.responses.length; i++) {
        if (!response.responses[i].success) {
          const errorCode = response.responses[i].error?.code;
          if (
            errorCode === 'messaging/invalid-registration-token' ||
            errorCode === 'messaging/registration-token-not-registered'
          ) {
            await this.deviceTokenRepo.update(
              { token: tokenStrings[i] },
              { isActive: false },
            );
            this.logger.debug(`Deactivated stale token: ${tokenStrings[i]}`);
          }
        }
      }

      this.logger.debug(
        `Push sent to user ${userId}: ${response.successCount} success, ${response.failureCount} failures`,
      );
    } catch (error) {
      this.logger.error(
        `Failed to send push to user ${userId}: ${error.message}`,
      );
    }
  }

  // ─── Dispatch Unsent Notifications ───

  async dispatchPendingNotifications(): Promise<number> {
    const now = new Date();
    const pending = await this.notificationRepo.find({
      where: {
        isSent: false,
        isCancelled: false,
        scheduledAt: LessThanOrEqual(now),
      },
      take: 100,
    });

    if (pending.length > 0) {
      this.logger.log(
        `Found ${pending.length} pending notifications to dispatch (now=${now.toISOString()})`,
      );
    }

    let dispatched = 0;

    for (const notification of pending) {
      // Check user notification preferences before dispatching
      if (await this.isNotificationDisabledByUser(notification.userId, notification.type)) {
        // User disabled this type — cancel it silently
        await this.notificationRepo.update(
          { uuid: notification.uuid },
          { isCancelled: true },
        );
        this.logger.debug(
          `Cancelled notification ${notification.uuid} — user ${notification.userId} disabled type "${notification.type}"`,
        );
        continue;
      }

      this.logger.log(
        `Dispatching notification ${notification.uuid} to user ${notification.userId}: "${notification.title}" (scheduledAt=${notification.scheduledAt})`,
      );

      await this.sendPushToUser(
        notification.userId,
        notification.title,
        notification.body,
        {
          type: notification.type,
          referenceType: notification.referenceType || '',
          referenceId: notification.referenceId || '',
          notificationId: notification.uuid,
        },
      );

      await this.notificationRepo.update(
        { uuid: notification.uuid },
        { isSent: true, sentAt: new Date() },
      );

      dispatched++;
    }

    return dispatched;
  }

  async dispatchSingleNotification(notificationId: string): Promise<void> {
    const notification = await this.notificationRepo.findOne({
      where: { uuid: notificationId },
    });

    if (!notification) {
      throw new NotFoundException('Notification not found');
    }

    if (notification.isSent) {
      throw new BadRequestException('Notification already sent');
    }

    if (notification.isCancelled) {
      throw new BadRequestException('Notification is cancelled');
    }

    // Check user notification preferences
    if (await this.isNotificationDisabledByUser(notification.userId, notification.type)) {
      throw new BadRequestException(
        `User has disabled "${notification.type}" notifications. Cannot send.`,
      );
    }

    // Check if user has active device tokens
    const tokens = await this.deviceTokenRepo.find({
      where: { userId: notification.userId, isActive: true },
    });

    if (tokens.length === 0) {
      throw new BadRequestException(
        'User has no active device tokens. The notification cannot be delivered.',
      );
    }

    await this.sendPushToUser(
      notification.userId,
      notification.title,
      notification.body,
      {
        type: notification.type,
        referenceType: notification.referenceType || '',
        referenceId: notification.referenceId || '',
        notificationId: notification.uuid,
      },
    );

    await this.notificationRepo.update(
      { uuid: notification.uuid },
      { isSent: true, sentAt: new Date() },
    );
  }

  // ─── Cleanup ───

  async cancelPendingByReference(
    referenceType: string,
    referenceIds: string[],
  ): Promise<number> {
    if (referenceIds.length === 0) return 0;

    const result = await this.notificationRepo.update(
      {
        referenceType,
        referenceId: In(referenceIds),
        isSent: false,
        isCancelled: false,
      },
      { isCancelled: true },
    );

    const cancelled = result.affected || 0;
    if (cancelled > 0) {
      this.logger.log(
        `Cancelled ${cancelled} pending notifications for ${referenceType} (${referenceIds.length} refs)`,
      );
    }
    return cancelled;
  }

  async cancelPendingByUser(
    userId: string,
    referenceType: string,
  ): Promise<number> {
    const result = await this.notificationRepo.update(
      {
        userId,
        referenceType,
        isSent: false,
        isCancelled: false,
      },
      { isCancelled: true },
    );

    const cancelled = result.affected || 0;
    if (cancelled > 0) {
      this.logger.log(
        `Cancelled ${cancelled} pending ${referenceType} notifications for user ${userId}`,
      );
    }
    return cancelled;
  }

  // ─── User Preference Check ───

  private async isNotificationDisabledByUser(userId: string, type: string): Promise<boolean> {
    const user = await this.userRepo.findOne({ where: { uuid: userId } });
    if (!user) return false;

    switch (type) {
      case 'training_day_reminder':
        return user.notifyTrainingReminders === false;
      case 'event_reminder':
        return user.notifyEventReminders === false;
      case 'motivation':
        return user.notifyMotivation === false;
      default:
        return false; // manual and other types always dispatch
    }
  }

  // ─── Settings ───

  async getSetting(key: string): Promise<string | null> {
    const setting = await this.settingRepo.findOne({ where: { key } });
    return setting?.value || null;
  }

  async getSettings(): Promise<NotificationSettingEntity[]> {
    return this.settingRepo.find();
  }

  async updateSetting(key: string, value: string): Promise<void> {
    const existing = await this.settingRepo.findOne({ where: { key } });
    if (existing) {
      existing.value = value;
      await this.settingRepo.save(existing);
    } else {
      await this.settingRepo.save(
        new NotificationSettingEntity({ key, value }),
      );
    }
  }

  async seedDefaultSettings(): Promise<void> {
    const defaults = [
      { key: 'default_reminder_time', value: '08:00' },
      { key: 'auto_reminders_enabled', value: 'true' },
      { key: 'notification_timezone', value: 'America/Denver' },
      { key: 'motivation_enabled', value: 'false' },
      { key: 'motivation_inactivity_enabled', value: 'true' },
      { key: 'motivation_inactivity_days', value: '2' },
      { key: 'motivation_periodic_enabled', value: 'true' },
      { key: 'motivation_periodic_days', value: '3' },
    ];

    for (const def of defaults) {
      const existing = await this.settingRepo.findOne({
        where: { key: def.key },
      });
      if (!existing) {
        await this.settingRepo.save(new NotificationSettingEntity(def));
        this.logger.log(`Seeded notification setting: ${def.key} = ${def.value}`);
      }
    }
  }

  // ─── Manual Notification (Admin) ───

  async sendManualNotification(params: {
    title: string;
    body: string;
    userId?: string;
    userIds?: string[];
  }): Promise<{ sentCount: number; totalTargeted: number }> {
    let targetUserIds: string[] = [];

    if (params.userId) {
      // Single user
      targetUserIds = [params.userId];
    } else if (params.userIds && params.userIds.length > 0) {
      // Multiple specific users
      targetUserIds = params.userIds;
    } else {
      // All users with active device tokens
      const activeTokens = await this.deviceTokenRepo.find({
        where: { isActive: true },
        select: ['userId'],
      });
      targetUserIds = [...new Set(activeTokens.map((t) => t.userId))];
    }

    let sentCount = 0;

    for (const userId of targetUserIds) {
      // Create in-app notification record (immediately sent)
      await this.notificationRepo.save(
        new NotificationEntity({
          userId,
          type: 'manual',
          title: params.title,
          body: params.body,
          referenceType: null,
          referenceId: null,
          scheduledAt: new Date(),
          isRead: false,
          isSent: true,
          sentAt: new Date(),
        }),
      );

      // Send push notification
      await this.sendPushToUser(userId, params.title, params.body, {
        type: 'manual',
      });

      sentCount++;
    }

    this.logger.log(
      `Manual notification sent to ${sentCount}/${targetUserIds.length} users: "${params.title}"`,
    );

    return { sentCount, totalTargeted: targetUserIds.length };
  }

  async getUsersWithDeviceTokens(): Promise<
    Array<{ userId: string; tokenCount: number }>
  > {
    const result = await this.deviceTokenRepo
      .createQueryBuilder('dt')
      .select('dt.userId', 'userId')
      .addSelect('COUNT(*)', 'tokenCount')
      .where('dt.isActive = :isActive', { isActive: true })
      .groupBy('dt.userId')
      .getRawMany();

    return result;
  }

  async getUserDeviceTokens(
    userId: string,
  ): Promise<DeviceTokenEntity[]> {
    return this.deviceTokenRepo.find({
      where: { userId, isActive: true },
      order: { createdAt: 'DESC' },
    });
  }

  // ─── Admin Queries ───

  async getAllNotifications(
    page: number = 1,
    limit: number = 20,
    type?: string,
    status?: string,
    userId?: string,
  ) {
    const qb = this.notificationRepo
      .createQueryBuilder('n')
      .leftJoin('user', 'u', 'u.uuid = n.user_id::uuid')
      .addSelect('u.full_name', 'userFullName')
      .addSelect('u.email', 'userEmail')
      .orderBy('n.scheduled_at', 'DESC')
      .offset((page - 1) * limit)
      .limit(limit);

    if (type) {
      qb.andWhere('n.type = :type', { type });
    }

    if (status === 'sent') {
      qb.andWhere('n.is_sent = :isSent', { isSent: true });
      qb.andWhere('n.is_cancelled = :isCancelled', { isCancelled: false });
    } else if (status === 'pending') {
      qb.andWhere('n.is_sent = :isSent', { isSent: false });
      qb.andWhere('n.is_cancelled = :isCancelled', { isCancelled: false });
    } else if (status === 'cancelled') {
      qb.andWhere('n.is_cancelled = :isCancelled', { isCancelled: true });
    }

    if (userId) {
      qb.andWhere('n.user_id = :userId', { userId });
    }

    const raw = await qb.getRawAndEntities();
    const total = await qb.getCount();

    const notifications = raw.entities.map((n, i) => ({
      ...n,
      userFullName: raw.raw[i]?.userFullName || null,
      userEmail: raw.raw[i]?.userEmail || null,
    }));

    return {
      notifications,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async deleteNotification(notificationId: string): Promise<void> {
    // Soft-delete: mark as cancelled so the scheduler won't recreate it
    await this.notificationRepo.update(
      { uuid: notificationId },
      { isCancelled: true },
    );
  }

  async getNotificationStats() {
    const total = await this.notificationRepo.count({
      where: { isCancelled: false },
    });
    const sent = await this.notificationRepo.count({
      where: { isSent: true, isCancelled: false },
    });
    const pending = await this.notificationRepo.count({
      where: { isSent: false, isCancelled: false },
    });
    const trainingReminders = await this.notificationRepo.count({
      where: { type: 'training_day_reminder', isCancelled: false },
    });
    const eventReminders = await this.notificationRepo.count({
      where: { type: 'event_reminder', isCancelled: false },
    });
    const motivationNotifications = await this.notificationRepo.count({
      where: { type: 'motivation', isCancelled: false },
    });

    return { total, sent, pending, trainingReminders, eventReminders, motivationNotifications };
  }

  async getNotificationReference(notificationId: string) {
    const notification = await this.notificationRepo.findOne({
      where: { uuid: notificationId },
    });

    if (!notification) return null;

    if (
      notification.referenceType === 'training_plan_day' &&
      notification.referenceId
    ) {
      const day = await this.planDayRepo
        .createQueryBuilder('day')
        .innerJoin('day.plan', 'plan')
        .leftJoin('day.session', 'session')
        .addSelect([
          'plan.uuid',
          'plan.userId',
          'plan.durationDays',
          'plan.daysPerWeek',
          'plan.preferredDays',
          'plan.level',
          'plan.startDate',
          'plan.endDate',
          'plan.status',
        ])
        .addSelect(['session.uuid', 'session.name', 'session.level'])
        .where('day.uuid = :id', { id: notification.referenceId })
        .getOne();

      if (!day) return { referenceType: 'training_plan_day', data: null };

      return {
        referenceType: 'training_plan_day',
        data: {
          day: {
            uuid: day.uuid,
            date: day.date,
            dayOrder: day.dayOrder,
            isCompleted: day.isCompleted,
            completedAt: day.completedAt,
          },
          session: day.session
            ? {
                uuid: day.session.uuid,
                name: day.session.name,
                level: day.session.level,
              }
            : null,
          plan: day.plan
            ? {
                uuid: day.plan.uuid,
                durationDays: day.plan.durationDays,
                daysPerWeek: day.plan.daysPerWeek,
                preferredDays: day.plan.preferredDays,
                level: day.plan.level,
                startDate: day.plan.startDate,
                endDate: day.plan.endDate,
                status: day.plan.status,
              }
            : null,
        },
      };
    }

    if (
      notification.referenceType === 'plan_event' &&
      notification.referenceId
    ) {
      const event = await this.planEventRepo.findOne({
        where: { uuid: notification.referenceId },
      });

      if (!event) return { referenceType: 'plan_event', data: null };

      return {
        referenceType: 'plan_event',
        data: {
          event: {
            uuid: event.uuid,
            title: event.title,
            date: event.date,
            note: event.note,
            color: event.color,
          },
        },
      };
    }

    return { referenceType: notification.referenceType, data: null };
  }
}
