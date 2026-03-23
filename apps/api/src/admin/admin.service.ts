import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
import { UserRepository } from '@app/common/modules/user/repositories';
import { UserSessionRepository } from '@app/common/modules/session/repositories/session.repository';
import { UserActivityRepository } from '@app/common/modules/user-activity';
import { UserOtpRepository } from '@app/common/modules/user-otp/repositories/user-otp.repository';
import { UserQueryDto } from './dtos/user-query.dto';
import { AdminUserUpdateDto } from './dtos/user-update.dto';
import { Like, ILike, FindOptionsWhere } from 'typeorm';
import { UserEntity } from '@app/common/modules/user/entities/user.entity';
import { EmailService } from '@app/common/util/email.service';
import { OtpType } from '@app/common/constants/otp-type.enum';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UserProgressEntity } from '@app/common/modules/user-progress/entities/user-progress.entity';

@Injectable()
export class AdminService {
  constructor(
    private readonly userRepository: UserRepository,
    private readonly sessionRepository: UserSessionRepository,
    private readonly activityRepository: UserActivityRepository,
    private readonly otpRepository: UserOtpRepository,
    private readonly emailService: EmailService,
    @InjectRepository(UserProgressEntity)
    private readonly userProgressRepository: Repository<UserProgressEntity>,
  ) {}

  async getUsersWithPagination(query: UserQueryDto) {
    const { page, limit, sortBy, order, search, role, isActive, isUserVerified, position } = query;

    const skip = (page - 1) * limit;

    // Build where clause
    const where: FindOptionsWhere<UserEntity> = {};

    if (role) {
      where.role = role;
    }

    if (isActive !== undefined) {
      where.isActive = isActive;
    }

    if (isUserVerified !== undefined) {
      where.isUserVerified = isUserVerified;
    }

    if (position) {
      where.position = position as any;
    }

    // Handle search (email or fullName)
    let searchQuery = {};
    if (search) {
      searchQuery = [
        { ...where, email: ILike(`%${search}%`) },
        { ...where, fullName: ILike(`%${search}%`) },
      ];
    } else {
      searchQuery = where;
    }

    const [users, total] = await this.userRepository.findAndCount({
      where: searchQuery,
      take: limit,
      skip,
      order: {
        [sortBy]: order.toUpperCase(),
      },
      select: {
        uuid: true,
        email: true,
        fullName: true,
        dateOfBirth: true,
        position: true,
        role: true,
        isActive: true,
        isUserVerified: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    // Get session counts for each user
    const usersWithStats = await Promise.all(
      users.map(async (user) => {
        const activeSessions = await this.sessionRepository.count({
          where: { userId: user.uuid, isLoggedOut: false },
        });

        const lastSession = await this.sessionRepository.findOne({
          where: { userId: user.uuid },
          order: { loginTime: 'DESC' },
        });

        return {
          ...user,
          activeSessionsCount: activeSessions,
          lastLogin: lastSession?.loginTime || null,
        };
      })
    );

    return {
      users: usersWithStats,
      pagination: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getUserDetail(userId: string) {
    const user = await this.userRepository.findOne({
      where: { uuid: userId },
      select: {
        uuid: true,
        email: true,
        fullName: true,
        dateOfBirth: true,
        position: true,
        role: true,
        isActive: true,
        isUserVerified: true,
        policyAgreement: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Get statistics
    const totalSessions = await this.sessionRepository.count({
      where: { userId },
    });

    const activeSessions = await this.sessionRepository.count({
      where: { userId, isLoggedOut: false },
    });

    const lastSession = await this.sessionRepository.findOne({
      where: { userId },
      order: { loginTime: 'DESC' },
    });

    const sessions = await this.sessionRepository.find({
      where: { userId },
      order: { loginTime: 'DESC' },
      take: 10,
    });

    const accountAge = Math.floor(
      (Date.now() - new Date(user.createdAt).getTime()) / (1000 * 60 * 60 * 24)
    );

    // Get user progress
    const progress = await this.userProgressRepository.findOne({
      where: { userId },
    });

    // Calculate level progress if progress exists
    let userProgress = null;
    if (progress) {
      const pointsInCurrentLevel = progress.totalPoints % 2000;
      const levelProgress = (pointsInCurrentLevel / 2000) * 100;
      const pointsToNextLevel = 2000 - pointsInCurrentLevel;

      userProgress = {
        totalPoints: progress.totalPoints,
        currentLevel: progress.currentLevel,
        drillsCompleted: progress.drillsCompleted,
        perfectDrills: progress.perfectDrills,
        currentStreak: progress.currentStreak,
        bestStreak: progress.bestStreak,
        totalRepsCompleted: progress.totalRepsCompleted,
        totalCorrectReps: progress.totalCorrectReps,
        levelProgress,
        pointsToNextLevel,
        successRate: progress.totalRepsCompleted > 0
          ? (progress.totalCorrectReps / progress.totalRepsCompleted) * 100
          : 0,
        lastWorkoutAt: progress.lastWorkoutAt,
      };
    }

    return {
      ...user,
      statistics: {
        totalSessions,
        activeSessions,
        lastLogin: lastSession?.loginTime || null,
        accountAge,
      },
      userProgress,
      recentSessions: sessions,
    };
  }

  async updateUser(userId: string, updateDto: AdminUserUpdateDto) {
    const user = await this.userRepository.findOne({ where: { uuid: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Check if email is being changed and is already in use
    if (updateDto.email && updateDto.email !== user.email) {
      const existingUser = await this.userRepository.findOne({
        where: { email: updateDto.email },
      });

      if (existingUser) {
        throw new BadRequestException('Email is already in use');
      }
    }

    await this.userRepository.update({ uuid: userId }, updateDto as any);

    return await this.userRepository.findOne({ where: { uuid: userId } });
  }

  async getUserSessions(userId: string) {
    return await this.sessionRepository.find({
      where: { userId },
      order: { loginTime: 'DESC' },
    });
  }

  async logoutUserSession(userId: string, sessionId: string) {
    const session = await this.sessionRepository.findOne({
      where: { uuid: sessionId, userId },
    });

    if (!session) {
      throw new NotFoundException('Session not found');
    }

    await this.sessionRepository.update(
      { uuid: sessionId },
      { isLoggedOut: true }
    );

    return { message: 'Session logged out successfully' };
  }

  async logoutAllUserSessions(userId: string) {
    await this.sessionRepository.update(
      { userId },
      { isLoggedOut: true }
    );

    return { message: 'All sessions logged out successfully' };
  }

  async getUserActivity(userId: string, limit: number = 50) {
    return await this.activityRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
      take: limit,
    });
  }

  async resetUserPassword(userId: string) {
    const user = await this.userRepository.findOne({ where: { uuid: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Delete any existing OTP for this user
    await this.otpRepository.delete({ email: user.email, type: OtpType.PASSWORD });

    // Generate new OTP
    const otpCode = require('crypto').randomInt(100000, 999999).toString();
    const expiryTime = new Date();
    expiryTime.setMinutes(expiryTime.getMinutes() + 15);

    await this.otpRepository.save({
      email: user.email,
      otpCode,
      expiryTime,
      type: OtpType.PASSWORD,
    });

    // Send email
    const subject = 'Password Reset Request';
    const message = `Your password reset OTP code is: ${otpCode}. This code will expire in 15 minutes.`;
    await this.emailService.sendOTPEmail(user.email, subject, message);

    return { message: 'Password reset OTP sent to user email' };
  }

  async resendVerificationEmail(userId: string) {
    const user = await this.userRepository.findOne({ where: { uuid: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (user.isUserVerified) {
      throw new BadRequestException('User is already verified');
    }

    // Delete any existing OTP
    await this.otpRepository.delete({ email: user.email, type: OtpType.VERIFICATION });

    // Generate new OTP
    const otpCode = require('crypto').randomInt(100000, 999999).toString();
    const expiryTime = new Date();
    expiryTime.setMinutes(expiryTime.getMinutes() + 15);

    await this.otpRepository.save({
      email: user.email,
      otpCode,
      expiryTime,
      type: OtpType.VERIFICATION,
    });

    // Send email
    const subject = 'Email Verification';
    const message = `Your verification OTP code is: ${otpCode}`;
    await this.emailService.sendOTPEmail(user.email, subject, message);

    return { message: 'Verification email sent successfully' };
  }

  async exportUsers(query: UserQueryDto) {
    const { search, role, isActive, isUserVerified, position } = query;

    // Build where clause (no pagination for export)
    const where: FindOptionsWhere<UserEntity> = {};

    if (role) where.role = role;
    if (isActive !== undefined) where.isActive = isActive;
    if (isUserVerified !== undefined) where.isUserVerified = isUserVerified;
    if (position) where.position = position as any;

    let searchQuery = {};
    if (search) {
      searchQuery = [
        { ...where, email: ILike(`%${search}%`) },
        { ...where, fullName: ILike(`%${search}%`) },
      ];
    } else {
      searchQuery = where;
    }

    const users = await this.userRepository.find({
      where: searchQuery,
      select: {
        uuid: true,
        email: true,
        fullName: true,
        dateOfBirth: true,
        position: true,
        role: true,
        isActive: true,
        isUserVerified: true,
        createdAt: true,
      },
    });

    // Convert to CSV format
    const headers = ['ID', 'Email', 'Full Name', 'Date of Birth', 'Position', 'Role', 'Active', 'Verified', 'Created At'];
    const csvRows = [headers.join(',')];

    users.forEach(user => {
      const row = [
        user.uuid,
        user.email,
        `"${user.fullName}"`,
        user.dateOfBirth || '',
        user.position || '',
        user.role,
        user.isActive,
        user.isUserVerified,
        user.createdAt,
      ];
      csvRows.push(row.join(','));
    });

    return csvRows.join('\n');
  }

  async getEnhancedStats() {
    const totalUsers = await this.userRepository.count();
    const activeUsers = await this.userRepository.count({ where: { isActive: true } });
    const verifiedUsers = await this.userRepository.count({ where: { isUserVerified: true } });
    const inactiveUsers = await this.userRepository.count({ where: { isActive: false } });
    const unverifiedUsers = await this.userRepository.count({ where: { isUserVerified: false } });

    const activeSessions = await this.sessionRepository.count({ where: { isLoggedOut: false } });

    // Users by position
    const positions = ['ST', 'LW', 'CAM', 'RW', 'CM', 'DM', 'LB', 'CB1', 'CB2', 'RB', 'GK'];
    const usersByPosition = await Promise.all(
      positions.map(async (position) => ({
        position,
        count: await this.userRepository.count({ where: { position: position as any } }),
      }))
    );

    // Recent registrations (last 30 days)
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const recentRegistrations = await this.userRepository
      .createQueryBuilder('user')
      .where('user.createdAt >= :date', { date: thirtyDaysAgo })
      .getCount();

    return {
      totalUsers,
      activeUsers,
      verifiedUsers,
      inactiveUsers,
      unverifiedUsers,
      activeSessions,
      usersByPosition: usersByPosition.filter(p => p.count > 0),
      recentRegistrations,
    };
  }
}
