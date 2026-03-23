import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { DeviceTokenEntity } from './entities/device-token.entity';
import { NotificationEntity } from './entities/notification.entity';
import { NotificationSettingEntity } from './entities/notification-setting.entity';
import { MotivationContentEntity } from './entities/motivation-content.entity';
import { MotivationNotificationLogEntity } from './entities/motivation-notification-log.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      DeviceTokenEntity,
      NotificationEntity,
      NotificationSettingEntity,
      MotivationContentEntity,
      MotivationNotificationLogEntity,
    ]),
  ],
  exports: [TypeOrmModule],
})
export class NotificationRepositoryModule {}
