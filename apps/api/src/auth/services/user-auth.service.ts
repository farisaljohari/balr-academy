import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import * as argon2 from 'argon2';
import { timingSafeEqual } from 'crypto';
import { AuthService } from '../../../libs/common/src/auth/services/auth.service';
import { OtpType } from '../../../libs/common/src/constants/otp-type.enum';
import { HelperHashService } from '../../../libs/common/src/helper/services';
import { UserSessionRepository } from '../../../libs/common/src/modules/session/repositories/session.repository';
import { UserOtpRepository } from '../../../libs/common/src/modules/user-otp/repositories/user-otp.repository';
import { UserEntity } from '../../../libs/common/src/modules/user/entities/user.entity';
import { UserRepository } from '../../../libs/common/src/modules/user/repositories';
import { UserActivityRepository } from '../../../libs/common/src/modules/user-activity';
import { ActivityType } from '../../../libs/common/src/modules/user-activity/entities/user-activity.entity';
import { EmailService } from '../../../libs/common/src/util/email.service';
import { Request } from 'express';
import { ResetPasswordDto, UserOtpDto, VerifyOtpDto } from '../dtos';
import { UserSignUpDto } from '../dtos/user-auth.dto';
import { UserLoginDto } from '../dtos/user-login.dto';

@Injectable()
export class UserAuthService {
  constructor(
    private readonly userRepository: UserRepository,
    private readonly sessionRepository: UserSessionRepository,
    private readonly otpRepository: UserOtpRepository,
    private readonly helperHashService: HelperHashService,
    private readonly authService: AuthService,
    private readonly emailService: EmailService,
    private readonly activityRepository: UserActivityRepository,
  ) {}

  async signUp(userSignUpDto: UserSignUpDto): Promise<UserEntity> {
    const findUser = await this.findUser(userSignUpDto.email);
    if (findUser) {
      // Generic error — don't reveal account status (prevents email enumeration)
      throw new BadRequestException('Unable to create account. Please try again or use a different email.');
    }

    if (!userSignUpDto.policyAgreement) {
      throw new BadRequestException('You must accept the policy to register');
    }

    // Verify OTP atomically during signup (prevents bypassing email verification)
    const otp = await this.otpRepository.findOne({
      where: { email: userSignUpDto.email, type: OtpType.VERIFICATION },
    });

    if (!otp) {
      throw new BadRequestException('Please verify your email first.');
    }

    if (otp.expiryTime < new Date()) {
      await this.otpRepository.delete({ uuid: otp.uuid });
      throw new BadRequestException('Verification code has expired. Please request a new one.');
    }

    if (!this.otpEquals(otp.otpCode, userSignUpDto.otpCode)) {
      const newAttempts = (otp.failedAttempts || 0) + 1;
      if (newAttempts >= UserAuthService.OTP_MAX_FAILED_ATTEMPTS) {
        await this.otpRepository.delete({ uuid: otp.uuid });
        throw new BadRequestException('Too many failed attempts. Please request a new code.');
      }
      await this.otpRepository.update({ uuid: otp.uuid }, { failedAttempts: newAttempts });
      throw new BadRequestException(`Invalid verification code. ${UserAuthService.OTP_MAX_FAILED_ATTEMPTS - newAttempts} attempts remaining.`);
    }

    // OTP verified — atomic delete (only succeeds if OTP still exists, prevents race condition)
    const deleteResult = await this.otpRepository.delete({ uuid: otp.uuid });
    if (deleteResult.affected === 0) {
      throw new BadRequestException('Verification code already used. Please request a new one.');
    }

    const salt = this.helperHashService.randomSalt(10);
    const hashedPassword = await this.helperHashService.bcrypt(
      userSignUpDto.password,
      salt,
    );

    try {
      const user = await this.userRepository.save({
        email: userSignUpDto.email,
        password: hashedPassword,
        fullName: userSignUpDto.fullName,
        dateOfBirth: userSignUpDto.dateOfBirth,
        position: userSignUpDto.position,
        gender: userSignUpDto.gender ?? null,
        country: userSignUpDto.country ?? null,
        policyAgreement: userSignUpDto.policyAgreement,
        isUserVerified: true,
      });

      return user;
    } catch (error) {
      throw new BadRequestException('Failed to register user');
    }
  }

  async findUser(email: string) {
    return await this.userRepository.findOne({
      where: {
        email,
      },
    });
  }

async resetPassword(dto: ResetPasswordDto) {
    const user = await this.findUser(dto.email);
    if (!user) {
      throw new BadRequestException('User not found');
    }

    // Verify OTP inline (atomic: verify + reset in one call)
    const otp = await this.otpRepository.findOne({
      where: { email: dto.email, type: OtpType.PASSWORD },
    });

    if (!otp) {
      throw new BadRequestException('No OTP found. Please request a new code.');
    }

    if (otp.expiryTime < new Date()) {
      await this.otpRepository.delete({ uuid: otp.uuid });
      throw new BadRequestException('Verification code has expired. Please request a new one.');
    }

    if (!this.otpEquals(otp.otpCode, dto.otpCode)) {
      const newAttempts = (otp.failedAttempts || 0) + 1;
      if (newAttempts >= UserAuthService.OTP_MAX_FAILED_ATTEMPTS) {
        await this.otpRepository.delete({ uuid: otp.uuid });
        throw new BadRequestException('Too many failed attempts. Please request a new code.');
      }
      await this.otpRepository.update({ uuid: otp.uuid }, { failedAttempts: newAttempts });
      throw new BadRequestException(`Invalid verification code. ${UserAuthService.OTP_MAX_FAILED_ATTEMPTS - newAttempts} attempts remaining.`);
    }

    // Atomic delete — prevents race condition where two requests verify same OTP
    const deleteResult = await this.otpRepository.delete({ uuid: otp.uuid });
    if (deleteResult.affected === 0) {
      throw new BadRequestException('Verification code already used. Please request a new one.');
    }

    // Hash and update password
    const salt = this.helperHashService.randomSalt(10);
    const hashedPassword = await this.helperHashService.bcrypt(dto.newPassword, salt);
    await this.userRepository.update({ uuid: user.uuid }, { password: hashedPassword });
  }

  async userLogin(data: UserLoginDto, req?: Request) {
    const user = await this.authService.validateUser(data.email, data.password);

    if (!user) {
      throw new UnauthorizedException('Invalid login credentials.');
    }

    if (!user.isActive) {
      // Check if account is in grace period (can be reactivated)
      if (user.deletionScheduledAt && new Date() < user.deletionScheduledAt) {
        const daysLeft = Math.ceil(
          (user.deletionScheduledAt.getTime() - Date.now()) / (1000 * 60 * 60 * 24),
        );
        throw new UnauthorizedException(
          `ACCOUNT_PENDING_DELETION:${daysLeft}`,
        );
      }
      throw new UnauthorizedException('This account has been permanently deleted.');
    }

    // Extract device information from request
    const userAgent = req?.headers['user-agent'] || '';
    const ipAddress = req?.ip || req?.connection?.remoteAddress || '';
    const deviceInfo = this.parseDeviceInfo(userAgent);

    // Create new session (allow multiple concurrent sessions per user)
    const session = await this.authService.createSession({
      userId: user.uuid,
      loginTime: new Date(),
      isLoggedOut: false,
      userAgent,
      ipAddress,
      ...deviceInfo,
    });

    // Track login activity
    this.activityRepository.save({
      userId: user.uuid,
      activityType: ActivityType.LOGIN,
      description: `User logged in from ${deviceInfo.os || 'Unknown'} (${deviceInfo.deviceType || 'unknown'})`,
      ipAddress,
      userAgent,
    }).catch(() => { /* non-blocking — don't fail login if activity tracking fails */ });

    return await this.authService.login({
      email: user.email,
      userId: user.uuid,
      uuid: user.uuid,
      role: user.role,
      sessionId: session.uuid,
    });
  }

  private parseDeviceInfo(userAgent: string): {
    deviceType?: string;
    browser?: string;
    os?: string;
  } {
    const ua = userAgent.toLowerCase();

    // Detect OS first (needed for accurate detection)
    let os = 'Unknown';
    if (ua.includes('iphone') || ua.includes('ipad') || ua.includes('ipod')) {
      os = 'iOS';
    } else if (ua.includes('android')) {
      os = 'Android';
    } else if (ua.includes('windows')) {
      os = 'Windows';
    } else if (ua.includes('mac os') || ua.includes('macintosh')) {
      os = 'macOS';
    } else if (ua.includes('linux')) {
      os = 'Linux';
    }

    // Detect device type
    let deviceType = 'desktop';
    if (/(ipad|tablet|playbook|silk)|(android(?!.*mobi))/i.test(userAgent)) {
      deviceType = 'tablet';
    } else if (/(mobile|iphone|ipod|android.*mobi|blackberry|opera mini|iemobile)/i.test(userAgent)) {
      deviceType = 'mobile';
    }

    // Detect browser (order matters - check specific ones first)
    let browser = 'Unknown';
    if (ua.includes('firefox') && !ua.includes('seamonkey')) {
      browser = 'Firefox';
    } else if (ua.includes('edg')) {
      browser = 'Edge';
    } else if (ua.includes('opr') || ua.includes('opera')) {
      browser = 'Opera';
    } else if (ua.includes('chrome') && !ua.includes('edg') && !ua.includes('opr')) {
      browser = 'Chrome';
    } else if (ua.includes('safari') && !ua.includes('chrome') && !ua.includes('chromium')) {
      browser = 'Safari';
    } else if (ua.includes('trident') || ua.includes('msie')) {
      browser = 'Internet Explorer';
    }

    return { deviceType, browser, os };
  }

  async deleteUser(uuid: string) {
    const user = await this.findOneById(uuid);
    if (!user) {
      throw new BadRequestException('User does not found');
    }
    return await this.userRepository.update({ uuid }, { isActive: false });
  }

  async findOneById(id: string): Promise<UserEntity> {
    return await this.userRepository.findOne({ where: { uuid: id } });
  }

  static readonly OTP_COOLDOWN_SECONDS = 60;
  static readonly OTP_MAX_FAILED_ATTEMPTS = 5;

  /** Constant-time OTP comparison to prevent timing attacks */
  private otpEquals(a: string, b: string): boolean {
    if (a.length !== b.length) return false;
    try {
      return timingSafeEqual(Buffer.from(a), Buffer.from(b));
    } catch {
      return false;
    }
  }

  async generateOTP(data: UserOtpDto): Promise<void> {
    // For password reset, silently return if email doesn't exist
    // (don't reveal whether an account exists — prevents email enumeration)
    if (data.type === OtpType.PASSWORD) {
      const user = await this.findUser(data.email);
      if (!user) {
        return; // Silent success — no OTP generated, no email sent
      }
    }

    // For signup verification, silently skip if email is already registered
    // (don't reveal whether an account exists — prevents email enumeration)
    if (data.type === OtpType.VERIFICATION) {
      const existingUser = await this.findUser(data.email);
      if (existingUser) {
        return; // Silent success — no OTP generated, no email sent
      }
    }

    // Server-side cooldown: reject if OTP was sent less than 60s ago
    // Use DB-level time comparison to avoid timezone mismatches
    const recentOtp = await this.otpRepository
      .createQueryBuilder('otp')
      .where('otp.email = :email', { email: data.email })
      .andWhere('otp.type = :type', { type: data.type })
      .andWhere(`otp.created_at > NOW() - INTERVAL '${UserAuthService.OTP_COOLDOWN_SECONDS} seconds'`)
      .select(['otp.uuid', 'otp.created_at'])
      .getOne();

    if (recentOtp) {
      throw new BadRequestException(
        `Please wait before requesting a new code.`,
      );
    }

    await this.otpRepository.delete({ email: data.email, type: data.type });
    const otpCode = require('crypto').randomInt(100000, 999999).toString();
    const expiryTime = new Date();
    expiryTime.setMinutes(expiryTime.getMinutes() + 3);
    await this.otpRepository.save({
      email: data.email,
      otpCode,
      expiryTime,
      type: data.type,
      failedAttempts: 0,
    });

    const { subject, purpose } = this.getOtpEmailConfig(data.type);
    const message = `Your BALR verification code is ${otpCode}. It expires in 3 minutes.`;
    this.emailService.sendOTPEmail(data.email, subject, message, purpose, otpCode);
  }

  private getOtpEmailConfig(type: OtpType): { subject: string; purpose: string } {
    switch (type) {
      case OtpType.VERIFICATION:
        return { subject: 'Verify Your Email - BALR', purpose: 'email_verification' };
      case OtpType.PASSWORD:
        return { subject: 'Reset Your Password - BALR', purpose: 'password_reset' };
      case OtpType.DELETE_ACCOUNT:
        return { subject: 'Confirm Account Deletion - BALR', purpose: 'delete_account' };
      case OtpType.CHANGE_PASSWORD:
        return { subject: 'Confirm Password Change - BALR', purpose: 'change_password' };
      default:
        return { subject: 'Your Verification Code - BALR', purpose: 'default' };
    }
  }

  async verifyOTP(data: VerifyOtpDto): Promise<boolean> {
    const otp = await this.otpRepository.findOne({
      where: { email: data.email, type: data.type },
    });

    if (!otp) {
      throw new BadRequestException('No verification code found. Please request a new one.');
    }

    if (otp.expiryTime < new Date()) {
      await this.otpRepository.delete({ uuid: otp.uuid });
      throw new BadRequestException('Verification code has expired. Please request a new one.');
    }

    if (otp.otpCode !== data.otpCode) {
      // Increment failed attempts
      const newAttempts = (otp.failedAttempts || 0) + 1;
      if (newAttempts >= UserAuthService.OTP_MAX_FAILED_ATTEMPTS) {
        await this.otpRepository.delete({ uuid: otp.uuid });
        throw new BadRequestException('Too many failed attempts. Please request a new code.');
      }
      await this.otpRepository.update({ uuid: otp.uuid }, { failedAttempts: newAttempts });
      throw new BadRequestException(`Invalid verification code. ${UserAuthService.OTP_MAX_FAILED_ATTEMPTS - newAttempts} attempts remaining.`);
    }

    if (data.type == OtpType.VERIFICATION) {
      await this.userRepository.update(
        { email: data.email },
        { isUserVerified: true },
      );
    }

    // Delete consumed OTP to prevent replay attacks
    await this.otpRepository.delete({ uuid: otp.uuid });

    return true;
  }

  async userList(): Promise<UserEntity[]> {
    return await this.userRepository.find({
      where: { isActive: true },
      select: {
        fullName: true,
        email: true,
        isActive: true,
      },
    });
  }

  async refreshToken(
    userId: string,
    refreshToken: string,
    sessionId: string,
  ) {
    // Get session and validate refresh token against session (not user)
    const session = await this.sessionRepository.findOne({
      where: { uuid: sessionId, userId },
    });

    if (!session || session.isLoggedOut) {
      throw new ForbiddenException('Session is no longer valid. Please login again.');
    }

    if (!session.refreshToken) {
      throw new ForbiddenException('Access Denied');
    }

    // Validate refresh token against session's refresh token
    const refreshTokenMatches = await argon2.verify(
      session.refreshToken,
      refreshToken,
    );

    if (!refreshTokenMatches) {
      throw new ForbiddenException('Access Denied');
    }

    // Get user and verify account is still active
    const user = await this.userRepository.findOne({ where: { uuid: userId } });
    if (!user || !user.isActive) {
      throw new ForbiddenException('Account is no longer active. Please login again.');
    }

    // Generate new tokens
    const tokens = await this.authService.getTokens({
      email: user.email,
      userId: user.uuid,
      uuid: user.uuid,
      sessionId,
      role: user.role,
    });

    // Update session's refresh token (not user's)
    await this.authService.updateSessionRefreshToken(sessionId, tokens.refreshToken);
    return tokens;
  }

  async logoutAllDevices(userId: string) {
    // Mark all user's sessions as logged out and clear refresh tokens
    await this.sessionRepository.update(
      { userId },
      { isLoggedOut: true, refreshToken: null },
    );
    return { message: 'Successfully logged out from all devices' };
  }

  async getActiveSessions(userId: string) {
    // Get all active sessions for the user
    return await this.sessionRepository.find({
      where: {
        userId,
        isLoggedOut: false,
      },
      order: {
        loginTime: 'DESC',
      },
    });
  }

  async logoutSession(userId: string, sessionId: string) {
    // Logout a specific session
    const session = await this.sessionRepository.findOne({
      where: { uuid: sessionId, userId },
    });

    if (!session) {
      throw new BadRequestException('Session not found');
    }

    // Mark session as logged out and clear refresh token
    await this.sessionRepository.update(
      { uuid: sessionId },
      { isLoggedOut: true, refreshToken: null },
    );

    return { message: 'Session logged out successfully' };
  }
}
