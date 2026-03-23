import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { UserRepositoryModule } from '../../libs/common/src/modules/user/user.repository.module';
import { UserRepository } from '../../libs/common/src/modules/user/repositories';
import { UserSessionRepository } from '../../libs/common/src/modules/session/repositories/session.repository';
import { UserActivityRepositoryModule, UserActivityRepository } from '../../libs/common/src/modules/user-activity';
import { UserOtpRepository } from '../../libs/common/src/modules/user-otp/repositories/user-otp.repository';
import { EmailService } from '../../libs/common/src/util/email.service';
import { UserProgressEntity } from '../../libs/common/src/modules/user-progress/entities/user-progress.entity';

@Module({
  imports: [
    UserRepositoryModule,
    UserActivityRepositoryModule,
    TypeOrmModule.forFeature([UserProgressEntity]),
  ],
  controllers: [AdminController],
  providers: [
    AdminService,
    UserRepository,
    UserSessionRepository,
    UserActivityRepository,
    UserOtpRepository,
    EmailService,
  ],
  exports: [AdminService],
})
export class AdminModule {}
