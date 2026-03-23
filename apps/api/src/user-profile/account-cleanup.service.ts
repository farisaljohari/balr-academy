import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { InjectRepository } from '@nestjs/typeorm';
import { LessThan, Repository } from 'typeorm';
import { UserEntity } from '@app/common/modules/user/entities/user.entity';
import { UserProfileService } from './user-profile.service';

@Injectable()
export class AccountCleanupService {
  private readonly logger = new Logger(AccountCleanupService.name);

  constructor(
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
    private readonly userProfileService: UserProfileService,
  ) {}

  // Run daily at 2 AM — permanently scrub accounts past their grace period
  @Cron('0 2 * * *')
  async cleanupExpiredAccounts() {
    this.logger.log('Running scheduled account cleanup...');

    const now = new Date();
    const expiredUsers = await this.userRepo.find({
      where: {
        isActive: false,
        deletionScheduledAt: LessThan(now),
      },
    });

    if (expiredUsers.length === 0) {
      this.logger.log('No expired accounts to clean up.');
      return;
    }

    this.logger.log(`Found ${expiredUsers.length} expired account(s) to scrub.`);

    for (const user of expiredUsers) {
      try {
        await this.userProfileService.permanentlyDeleteAccount(user.uuid);
      } catch (e) {
        this.logger.error(
          `Failed to scrub account ${user.uuid}: ${e.message}`,
        );
      }
    }

    this.logger.log(`Account cleanup complete. Processed ${expiredUsers.length} account(s).`);
  }
}
