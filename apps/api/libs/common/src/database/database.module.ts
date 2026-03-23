import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { DrillCategoryEntity } from '../modules/drill-category/entities/drill-category.entity';
import { DrillEntity } from '../modules/drill/entities/drill.entity';
import { ImprovesEntity } from '../modules/improves/entities/improves.entity';
import { UserSessionEntity } from '../modules/session/entities/session.entity';
import { UserOtpEntity } from '../modules/user-otp/entities';
import { UserEntity } from '../modules/user/entities/user.entity';
import { UserActivityEntity } from '../modules/user-activity/entities/user-activity.entity';
import { UserProgressEntity } from '../modules/user-progress/entities/user-progress.entity';
import { DrillSessionEntity } from '../modules/drill-session/entities/drill-session.entity';
import { SessionPlanEntity } from '../modules/session-plan/entities/session-plan.entity';
import { SessionDrillEntity } from '../modules/session-plan/entities/session-drill.entity';
import { UserSessionProgressEntity } from '../modules/session-plan/entities/user-session-progress.entity';
import { TrainingPlanEntity } from '../modules/training-plan/entities/training-plan.entity';
import { TrainingPlanDayEntity } from '../modules/training-plan/entities/training-plan-day.entity';
import { PlanEventEntity } from '../modules/training-plan/entities/plan-event.entity';
import { DeviceTokenEntity } from '../modules/notification/entities/device-token.entity';
import { NotificationEntity } from '../modules/notification/entities/notification.entity';
import { NotificationSettingEntity } from '../modules/notification/entities/notification-setting.entity';
import { MotivationContentEntity } from '../modules/notification/entities/motivation-content.entity';
import { MotivationNotificationLogEntity } from '../modules/notification/entities/motivation-notification-log.entity';
import { AppRatingEntity } from '../modules/app-rating/entities/app-rating.entity';
import { SnakeNamingStrategy } from './strategies';

@Module({
  imports: [
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (configService: ConfigService) => ({
        name: 'default',
        type: 'postgres',
        host: configService.get('AZURE_POSTGRESQL_HOST'),
        port: configService.get('AZURE_POSTGRESQL_PORT'),
        username: configService.get('AZURE_POSTGRESQL_USER'),
        password: configService.get('AZURE_POSTGRESQL_PASSWORD'),
        database: configService.get('AZURE_POSTGRESQL_DATABASE'),
        entities: [
          UserEntity,
          UserSessionEntity,
          UserOtpEntity,
          UserActivityEntity,
          DrillCategoryEntity,
          DrillEntity,
          ImprovesEntity,
          UserProgressEntity,
          DrillSessionEntity,
          SessionPlanEntity,
          SessionDrillEntity,
          UserSessionProgressEntity,
          TrainingPlanEntity,
          TrainingPlanDayEntity,
          PlanEventEntity,
          DeviceTokenEntity,
          NotificationEntity,
          NotificationSettingEntity,
          MotivationContentEntity,
          MotivationNotificationLogEntity,
          AppRatingEntity,
        ],
        namingStrategy: new SnakeNamingStrategy(),
        synchronize:
          process.env.NODE_ENV === 'development' &&
          Boolean(JSON.parse(configService.get('AZURE_POSTGRESQL_SYNC') || 'false')),
        logging: false,
        extra: {
          charset: 'utf8mb4',
          max: 20, // set pool max size
          idleTimeoutMillis: 5000, // close idle clients after 5 second
          connectionTimeoutMillis: 11000, // return an error after 11 second if connection could not be established
          maxUses: 7500, // close (and replace) a connection after it has been used 7500 times (see below for discussion)
          ssl:
            configService.get('AZURE_POSTGRESQL_SSL') === 'true'
              ? {
                  rejectUnauthorized: false,
                }
              : undefined,
        },
        continuationLocalStorage: true,
      }),
    }),
  ],
})
export class DatabaseModule {}
