import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { UserEntity } from '@app/common/modules/user/entities/user.entity';
import { UserOtpEntity } from '@app/common/modules/user-otp/entities/user-otp.entity';
import { NotificationEntity } from '@app/common/modules/notification/entities/notification.entity';
import { DeviceTokenEntity } from '@app/common/modules/notification/entities/device-token.entity';
import { UserRepository } from '@app/common/modules/user/repositories/user.repository';
import { UserSessionRepository } from '@app/common/modules/session/repositories/session.repository';
import { UserOtpRepository } from '@app/common/modules/user-otp/repositories/user-otp.repository';
import { CommonModule } from '../../libs/common/src';
import { S3Module } from '../s3/s3.module';
import { AccountCleanupService } from './account-cleanup.service';
import { UserProfileController } from './user-profile.controller';
import { UserProfileService } from './user-profile.service';

@Module({
  imports: [
    TypeOrmModule.forFeature([UserEntity, UserOtpEntity, NotificationEntity, DeviceTokenEntity]),
    CommonModule,
    S3Module,
  ],
  controllers: [UserProfileController],
  providers: [
    UserProfileService,
    UserRepository,
    UserSessionRepository,
    UserOtpRepository,
    AccountCleanupService,
  ],
})
export class UserProfileModule {}
