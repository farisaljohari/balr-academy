import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ScheduleModule } from '@nestjs/schedule';
import { NotificationRepositoryModule } from '../../libs/common/src/modules/notification/notification.repository.module';
import { TrainingPlanRepositoryModule } from '../../libs/common/src/modules/training-plan/training-plan.repository.module';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { S3Module } from '../s3/s3.module';
import { NotificationsService } from './notifications.service';
import { NotificationSchedulerService } from './notification-scheduler.service';
import { NotificationBannerService } from './notification-banner.service';
import { MotivationNotificationService } from './motivation-notification.service';
import { NotificationsController } from './notifications.controller';
import { AdminNotificationsController } from './admin-notifications.controller';

@Module({
  imports: [
    ScheduleModule.forRoot(),
    NotificationRepositoryModule,
    TrainingPlanRepositoryModule,
    TypeOrmModule.forFeature([UserEntity]),
    S3Module,
  ],
  controllers: [NotificationsController, AdminNotificationsController],
  providers: [NotificationsService, NotificationSchedulerService, NotificationBannerService, MotivationNotificationService],
  exports: [NotificationsService],
})
export class NotificationsModule {}
