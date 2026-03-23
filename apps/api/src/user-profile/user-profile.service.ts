import { BadRequestException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { timingSafeEqual } from 'crypto';
import { UserRepository } from '@app/common/modules/user/repositories/user.repository';
import { UserSessionRepository } from '@app/common/modules/session/repositories/session.repository';
import { UserOtpRepository } from '@app/common/modules/user-otp/repositories/user-otp.repository';
import { OtpType } from '@app/common/constants/otp-type.enum';
import { NotificationEntity } from '@app/common/modules/notification/entities/notification.entity';
import { DeviceTokenEntity } from '@app/common/modules/notification/entities/device-token.entity';
import { HelperHashService } from '@app/common/helper/services';
import { EmailService } from '@app/common/util/email.service';
import { AuthService } from '@app/common/auth/services/auth.service';
import { S3Service } from '../s3/s3.service';
import { ChangePasswordDto, NotificationPreferencesDto, UpdateProfileDto, DeleteAccountDto } from './dtos';

@Injectable()
export class UserProfileService {
  private readonly logger = new Logger(UserProfileService.name);

  constructor(
    private readonly userRepository: UserRepository,
    private readonly sessionRepository: UserSessionRepository,
    private readonly otpRepository: UserOtpRepository,
    @InjectRepository(NotificationEntity)
    private readonly notificationRepo: Repository<NotificationEntity>,
    @InjectRepository(DeviceTokenEntity)
    private readonly deviceTokenRepo: Repository<DeviceTokenEntity>,
    private readonly s3Service: S3Service,
    private readonly helperHashService: HelperHashService,
    private readonly emailService: EmailService,
    private readonly authService: AuthService,
  ) {}

  async getProfile(userUuid: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Generate presigned URL for profile picture if it exists
    let profilePictureUrl = null;
    if (user.profilePicture) {
      try {
        const key = this.s3Service.extractKeyFromUrl(user.profilePicture);
        profilePictureUrl = await this.s3Service.getPresignedGetUrl(key);
      } catch (e) {
        this.logger.error('Failed to generate presigned URL for profile picture:', e);
      }
    }

    return {
      uuid: user.uuid,
      email: user.email,
      fullName: user.fullName,
      dateOfBirth: user.dateOfBirth,
      position: user.position,
      gender: user.gender,
      country: user.country,
      profilePicture: profilePictureUrl,
      isUserVerified: user.isUserVerified,
      createdAt: (user as any).createdAt,
    };
  }

  async updateProfile(userUuid: string, dto: UpdateProfileDto) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (dto.fullName !== undefined) user.fullName = dto.fullName;
    if (dto.dateOfBirth !== undefined) user.dateOfBirth = dto.dateOfBirth;
    if (dto.position !== undefined) user.position = dto.position;
    if (dto.gender !== undefined) user.gender = dto.gender;
    if (dto.country !== undefined) user.country = dto.country;

    await this.userRepository.save(user);

    return this.getProfile(userUuid);
  }

  async uploadProfilePicture(userUuid: string, file: Express.Multer.File) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Delete old profile picture if exists
    if (user.profilePicture) {
      await this.s3Service.deleteFile(user.profilePicture);
    }

    // Upload new picture — store the S3 key-based URL in DB
    const uploadedUrl = await this.s3Service.uploadFile(file, 'profile-pictures');

    user.profilePicture = uploadedUrl;
    await this.userRepository.save(user);

    // Return a presigned URL the client can use immediately
    const key = this.s3Service.extractKeyFromUrl(uploadedUrl);
    const presignedUrl = await this.s3Service.getPresignedGetUrl(key);

    return { profilePicture: presignedUrl };
  }

  async removeProfilePicture(userUuid: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (user.profilePicture) {
      await this.s3Service.deleteFile(user.profilePicture);
    }

    user.profilePicture = null;
    await this.userRepository.save(user);

    return { profilePicture: null };
  }

  async changePassword(userUuid: string, dto: ChangePasswordDto) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const isCurrentPasswordValid = await this.helperHashService.bcryptCompare(
      dto.currentPassword,
      user.password,
    );

    if (!isCurrentPasswordValid) {
      throw new BadRequestException('Current password is incorrect');
    }

    if (dto.currentPassword === dto.newPassword) {
      throw new BadRequestException('New password must be different from current password');
    }

    // Verify OTP
    await this.verifyAndConsumeOtp(user.email, dto.otpCode, OtpType.CHANGE_PASSWORD);

    const salt = this.helperHashService.randomSalt(10);
    const hashedPassword = await this.helperHashService.bcrypt(dto.newPassword, salt);

    await this.userRepository.update({ uuid: userUuid }, { password: hashedPassword });
  }

  async getNotificationPreferences(userUuid: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    return {
      notifyTrainingReminders: user.notifyTrainingReminders ?? true,
      notifyEventReminders: user.notifyEventReminders ?? true,
      notifyMotivation: user.notifyMotivation ?? true,
    };
  }

  async updateNotificationPreferences(
    userUuid: string,
    dto: NotificationPreferencesDto,
  ) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (dto.notifyTrainingReminders !== undefined) {
      user.notifyTrainingReminders = dto.notifyTrainingReminders;
    }
    if (dto.notifyEventReminders !== undefined) {
      user.notifyEventReminders = dto.notifyEventReminders;
    }
    if (dto.notifyMotivation !== undefined) {
      user.notifyMotivation = dto.notifyMotivation;
    }

    await this.userRepository.save(user);

    // Cancel any pending (unsent) notifications for disabled types
    const typesToCancel: string[] = [];
    if (dto.notifyTrainingReminders === false) typesToCancel.push('training_day_reminder');
    if (dto.notifyEventReminders === false) typesToCancel.push('event_reminder');
    if (dto.notifyMotivation === false) typesToCancel.push('motivation');

    if (typesToCancel.length > 0) {
      const result = await this.notificationRepo.update(
        {
          userId: userUuid,
          type: In(typesToCancel),
          isSent: false,
          isCancelled: false,
        },
        { isCancelled: true },
      );
      if (result.affected > 0) {
        this.logger.log(
          `Cancelled ${result.affected} pending notifications for user ${userUuid} (disabled types: ${typesToCancel.join(', ')})`,
        );
      }
    }

    return {
      notifyTrainingReminders: user.notifyTrainingReminders,
      notifyEventReminders: user.notifyEventReminders,
      notifyMotivation: user.notifyMotivation,
    };
  }

  static readonly DELETION_GRACE_DAYS = 30;

  async deleteAccount(userUuid: string, dto: DeleteAccountDto) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Verify password before deletion
    const isPasswordValid = await this.helperHashService.bcryptCompare(
      dto.password,
      user.password,
    );

    if (!isPasswordValid) {
      throw new BadRequestException('Incorrect password');
    }

    // Verify OTP
    await this.verifyAndConsumeOtp(user.email, dto.otpCode, OtpType.DELETE_ACCOUNT);

    // Schedule deletion with 30-day grace period
    const deletionDate = new Date();
    deletionDate.setDate(deletionDate.getDate() + UserProfileService.DELETION_GRACE_DAYS);

    this.logger.log(
      `Scheduling account deletion for user ${userUuid} (${user.email}) — grace period until ${deletionDate.toISOString()}`,
    );

    // 1. Deactivate account
    user.isActive = false;
    user.deletionScheduledAt = deletionDate;
    await this.userRepository.save(user);

    // 2. Logout all sessions
    await this.sessionRepository.update(
      { userId: userUuid },
      { isLoggedOut: true, refreshToken: null },
    );

    // 3. Deactivate all device tokens
    await this.deviceTokenRepo.update(
      { userId: userUuid },
      { isActive: false },
    );

    // 4. Cancel all pending notifications
    await this.notificationRepo.update(
      { userId: userUuid, isSent: false, isCancelled: false },
      { isCancelled: true },
    );

    this.logger.log(`Account scheduled for deletion: ${userUuid}`);

    // Send deletion confirmation email (fire-and-forget)
    this.emailService.sendAccountDeletedEmail(
      user.email,
      user.fullName || 'there',
      deletionDate,
    );

    return { deletionScheduledAt: deletionDate };
  }

  async verifyPasswordForUser(userUuid: string, password: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const isValid = await this.helperHashService.bcryptCompare(password, user.password);
    if (!isValid) {
      throw new BadRequestException('Incorrect password');
    }
  }

  async reactivateAccount(email: string, password: string) {
    // Use a single generic error for all failure cases to prevent email enumeration
    const genericError = 'Unable to reactivate account. Please check your credentials and try again.';

    const user = await this.userRepository.findOne({
      where: { email },
    });

    if (!user) {
      throw new BadRequestException(genericError);
    }

    // Verify password
    const isPasswordValid = await this.helperHashService.bcryptCompare(
      password,
      user.password,
    );

    if (!isPasswordValid) {
      throw new BadRequestException(genericError);
    }

    if (user.isActive || !user.deletionScheduledAt) {
      throw new BadRequestException(genericError);
    }

    // Check if still within grace period
    if (new Date() > user.deletionScheduledAt) {
      throw new BadRequestException(genericError);
    }

    user.isActive = true;
    user.deletionScheduledAt = null;
    await this.userRepository.save(user);

    this.logger.log(`Account reactivated for user ${user.uuid} (${user.email})`);

    // Send reactivation confirmation email (fire-and-forget)
    this.emailService.sendAccountReactivatedEmail(
      user.email,
      user.fullName || 'there',
    );

    // Create session and return tokens so the user is logged in immediately
    const session = await this.authService.createSession({
      userId: user.uuid,
      loginTime: new Date(),
      isLoggedOut: false,
    });

    const tokens = await this.authService.login({
      email: user.email,
      userId: user.uuid,
      uuid: user.uuid,
      role: user.role,
      sessionId: session.uuid,
    });

    return {
      message: 'Account reactivated successfully',
      token: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    };
  }

  async permanentlyDeleteAccount(userUuid: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userUuid },
    });

    if (!user) return;

    this.logger.log(`Permanently scrubbing account data for user ${userUuid}`);

    // Delete profile picture from S3
    if (user.profilePicture) {
      try {
        await this.s3Service.deleteFile(user.profilePicture);
      } catch (e) {
        this.logger.warn(`Failed to delete profile picture for user ${userUuid}: ${e.message}`);
      }
    }

    // Scrub personal data — use a valid bcrypt hash so compareSync won't crash
    const salt = this.helperHashService.randomSalt(10);
    const scrubPassword = await this.helperHashService.bcrypt(`DELETED_${userUuid}`, salt);

    user.fullName = 'Deleted User';
    user.email = `deleted_${userUuid}@deleted.balr`;
    user.profilePicture = null;
    user.refreshToken = null;
    user.password = scrubPassword;
    user.deletionScheduledAt = null;
    await this.userRepository.save(user);

    this.logger.log(`Account permanently deleted: ${userUuid}`);
  }

  async sendOtpForProfile(userEmail: string, type: OtpType) {
    // Server-side cooldown: reject if OTP was sent less than 60s ago
    // Use DB-level time comparison to avoid timezone mismatches
    const recentOtp = await this.otpRepository
      .createQueryBuilder('otp')
      .where('otp.email = :email', { email: userEmail })
      .andWhere('otp.type = :type', { type })
      .andWhere(`otp.created_at > NOW() - INTERVAL '${UserProfileService.OTP_COOLDOWN_SECONDS} seconds'`)
      .select(['otp.uuid', 'otp.created_at'])
      .getOne();

    if (recentOtp) {
      throw new BadRequestException(
        `Please wait before requesting a new code.`,
      );
    }

    await this.otpRepository.delete({ email: userEmail, type });
    const otpCode = require('crypto').randomInt(100000, 999999).toString();
    const expiryTime = new Date();
    expiryTime.setMinutes(expiryTime.getMinutes() + 3);
    await this.otpRepository.save({
      email: userEmail,
      otpCode,
      expiryTime,
      type,
      failedAttempts: 0,
    });

    const { subject, purpose } = this.getOtpEmailConfig(type);
    const message = `Your BALR verification code is ${otpCode}. It expires in 3 minutes.`;
    this.emailService.sendOTPEmail(userEmail, subject, message, purpose, otpCode);
  }

  private getOtpEmailConfig(type: OtpType): { subject: string; purpose: string } {
    switch (type) {
      case OtpType.DELETE_ACCOUNT:
        return { subject: 'Confirm Account Deletion - BALR', purpose: 'delete_account' };
      case OtpType.CHANGE_PASSWORD:
        return { subject: 'Confirm Password Change - BALR', purpose: 'change_password' };
      default:
        return { subject: 'Your Verification Code - BALR', purpose: 'default' };
    }
  }

  static readonly OTP_COOLDOWN_SECONDS = 60;
  static readonly OTP_MAX_FAILED_ATTEMPTS = 5;

  private async verifyAndConsumeOtp(email: string, otpCode: string, type: OtpType) {
    const otp = await this.otpRepository.findOne({
      where: { email, type },
    });

    if (!otp) {
      throw new BadRequestException('No verification code found. Please request a new one.');
    }

    if (otp.expiryTime < new Date()) {
      await this.otpRepository.delete({ uuid: otp.uuid });
      throw new BadRequestException('Verification code has expired. Please request a new one.');
    }

    if (!this.otpEquals(otp.otpCode, otpCode)) {
      const newAttempts = (otp.failedAttempts || 0) + 1;
      if (newAttempts >= UserProfileService.OTP_MAX_FAILED_ATTEMPTS) {
        await this.otpRepository.delete({ uuid: otp.uuid });
        throw new BadRequestException('Too many failed attempts. Please request a new code.');
      }
      await this.otpRepository.update({ uuid: otp.uuid }, { failedAttempts: newAttempts });
      throw new BadRequestException(`Invalid verification code. ${UserProfileService.OTP_MAX_FAILED_ATTEMPTS - newAttempts} attempts remaining.`);
    }

    // Atomic delete — prevents race condition where two requests verify same OTP
    const deleteResult = await this.otpRepository.delete({ uuid: otp.uuid });
    if (deleteResult.affected === 0) {
      throw new BadRequestException('Verification code already used. Please request a new one.');
    }
  }

  /** Constant-time OTP comparison to prevent timing attacks */
  private otpEquals(a: string, b: string): boolean {
    if (a.length !== b.length) return false;
    try {
      return timingSafeEqual(Buffer.from(a), Buffer.from(b));
    } catch {
      return false;
    }
  }
}
