import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import config from './config';
import { AuthenticationModule } from './auth/auth.module';
import { AdminModule } from './admin/admin.module';
import { DrillsModule } from './drills/drills.module';
import { ImprovesModule } from './improves/improves.module';
import { SeederModule } from './seeder/seeder.module';
import { UserProgressModule } from './user-progress/user-progress.module';
import { SessionPlansModule } from './session-plans/session-plans.module';
import { TrainingPlansModule } from './training-plans/training-plans.module';
import { NotificationsModule } from './notifications/notifications.module';
import { UserProfileModule } from './user-profile/user-profile.module';
import { AppRatingModule } from './app-rating/app-rating.module';
import { UserAuthController } from './auth/controllers/user-auth.controller';
import { APP_INTERCEPTOR } from '@nestjs/core';
import { LoggingInterceptor } from './interceptors/logging.interceptor';
@Module({
  imports: [
    ConfigModule.forRoot({
      load: config,
    }),
    AuthenticationModule,
    AdminModule,
    DrillsModule,
    ImprovesModule,
    SeederModule,
    UserProgressModule,
    SessionPlansModule,
    TrainingPlansModule,
    NotificationsModule,
    UserProfileModule,
    AppRatingModule,
  ],
  controllers: [UserAuthController],
  providers: [
    {
      provide: APP_INTERCEPTOR,
      useClass: LoggingInterceptor,
    },
  ],
})
export class AuthModule {}
