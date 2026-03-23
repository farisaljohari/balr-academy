import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { CommonModule } from '../../libs/common/src';
import { UserSessionRepository } from '../../libs/common/src/modules/session/repositories/session.repository';
import { UserActivityRepositoryModule } from '../../libs/common/src/modules/user-activity';
import { UserOtpRepository } from '../../libs/common/src/modules/user-otp/repositories/user-otp.repository';
import { UserRepository } from '../../libs/common/src/modules/user/repositories';
import { UserRepositoryModule } from '../../libs/common/src/modules/user/user.repository.module';
import { UserAuthController } from './controllers';
import { UserAuthService } from './services';

@Module({
  imports: [
    ConfigModule,
    UserRepositoryModule,
    UserActivityRepositoryModule,
    CommonModule,
  ],
  controllers: [UserAuthController],
  providers: [
    UserAuthService,
    UserRepository,
    UserSessionRepository,
    UserOtpRepository,
  ],
  exports: [UserAuthService],
})
export class AuthenticationModule {}
