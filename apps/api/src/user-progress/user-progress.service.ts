import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UserProgressEntity } from '@app/common/modules/user-progress/entities/user-progress.entity';
import { DrillSessionEntity, RepResult } from '@app/common/modules/drill-session/entities/drill-session.entity';
import { CompleteDrillSessionDto } from '@app/common/modules/drill-session/dtos/drill-session.dto';
import { UserSessionProgressEntity } from '@app/common/modules/session-plan/entities/user-session-progress.entity';

@Injectable()
export class UserProgressService {
  constructor(
    @InjectRepository(UserProgressEntity)
    private readonly userProgressRepository: Repository<UserProgressEntity>,
    @InjectRepository(DrillSessionEntity)
    private readonly drillSessionRepository: Repository<DrillSessionEntity>,
    @InjectRepository(UserSessionProgressEntity)
    private readonly userSessionProgressRepository: Repository<UserSessionProgressEntity>,
  ) {}

  // Get or create user progress
  async getUserProgress(userId: string): Promise<UserProgressEntity> {
    let progress = await this.userProgressRepository.findOne({
      where: { userId },
    });

    if (!progress) {
      progress = this.userProgressRepository.create({
        userId,
        totalPoints: 0,
        currentLevel: 1,
        drillsCompleted: 0,
        perfectDrills: 0,
        currentStreak: 0,
        bestStreak: 0,
        totalRepsCompleted: 0,
        totalCorrectReps: 0,
        completedDrillIds: [],
      });
      progress = await this.userProgressRepository.save(progress);
    }

    return progress;
  }

  // Complete a drill session and update user progress
  async completeDrillSession(
    userId: string,
    sessionData: CompleteDrillSessionDto,
  ): Promise<{ session?: DrillSessionEntity; progress: UserProgressEntity; alreadyCompleted: boolean; alreadyCompletedInSession?: boolean }> {
    // Get user progress first
    const progress = await this.getUserProgress(userId);

    // Plan context: always create new records and award points (isolated execution)
    if (sessionData.planDayId) {
      if (sessionData.drillType === 'goal') {
        return this._handleGoalDrillSession(userId, sessionData, progress, true);
      }
      return this._handleRegularDrillSession(userId, sessionData, progress, true);
    }

    // If sessionId is provided, check session-specific completion
    let alreadyCompletedInSession = false;
    if (sessionData.sessionId) {
      // Get or create session progress
      let sessionProgress = await this.userSessionProgressRepository.findOne({
        where: { userId, sessionId: sessionData.sessionId },
      });

      if (!sessionProgress) {
        sessionProgress = this.userSessionProgressRepository.create({
          userId,
          sessionId: sessionData.sessionId,
          completedDrillIds: [],
          lastAccessedAt: new Date(),
        });
        sessionProgress = await this.userSessionProgressRepository.save(sessionProgress);
      }

      // Check if drill was already completed in this specific session
      const sessionCompletedDrillIds = sessionProgress.completedDrillIds || [];
      alreadyCompletedInSession = sessionCompletedDrillIds.includes(sessionData.drillId);

      // If already completed in session, return early (no points awarded)
      if (alreadyCompletedInSession) {
        return {
          progress,
          alreadyCompleted: false, // Not globally completed, but in session
          alreadyCompletedInSession: true,
        };
      }
    } else {
      // No sessionId - check global completion
      const isAlreadyCompleted = progress.completedDrillIds?.includes(sessionData.drillId) ?? false;

      if (isAlreadyCompleted) {
        // Drill already completed globally - return progress without awarding points or saving session
        return {
          progress,
          alreadyCompleted: true,
          alreadyCompletedInSession: false,
        };
      }
    }

    // Handle goal drills differently
    if (sessionData.drillType === 'goal') {
      return this._handleGoalDrillSession(userId, sessionData, progress, false);
    }

    return this._handleRegularDrillSession(userId, sessionData, progress, false);
  }

  // Handle regular drill sessions (with_timer, without_timer)
  private async _handleRegularDrillSession(
    userId: string,
    sessionData: CompleteDrillSessionDto,
    progress: UserProgressEntity,
    isPlanContext: boolean,
  ): Promise<{ session?: DrillSessionEntity; progress: UserProgressEntity; alreadyCompleted: boolean; alreadyCompletedInSession?: boolean }> {
    // Validate required fields for regular drills
    if (!sessionData.repResults || !Array.isArray(sessionData.repResults)) {
      throw new Error('repResults is required for non-goal drills');
    }
    if (sessionData.totalReps === undefined || sessionData.repsCompleted === undefined) {
      throw new Error('totalReps and repsCompleted are required for non-goal drills');
    }

    // Calculate session statistics
    const correctReps = sessionData.repResults.filter(
      (r) => r.completedCorrectly,
    ).length;
    const successRate = (correctReps / sessionData.repsCompleted) * 100;

    // Calculate total score
    let totalScore = 0;
    sessionData.repResults.forEach((rep) => {
      totalScore += rep.pointsEarned;
    });

    // No perfect drill bonus - just 50 points per correct rep

    // Calculate rep times
    const repTimes = sessionData.repResults.map((r) => r.repTime);
    const avgRepTime =
      repTimes.length > 0
        ? repTimes.reduce((a, b) => a + b, 0) / repTimes.length
        : 0;
    const fastestRepTime = repTimes.length > 0 ? Math.min(...repTimes) : 0;
    const slowestRepTime = repTimes.length > 0 ? Math.max(...repTimes) : 0;

    // Calculate best streak in this session
    let currentStreak = 0;
    let bestStreak = 0;
    sessionData.repResults.forEach((rep) => {
      if (rep.completedCorrectly) {
        currentStreak++;
        if (currentStreak > bestStreak) {
          bestStreak = currentStreak;
        }
      } else {
        currentStreak = 0;
      }
    });

    // Create drill session record
    const session = this.drillSessionRepository.create({
      userId,
      drillId: sessionData.drillId,
      totalReps: sessionData.totalReps,
      repsCompleted: sessionData.repsCompleted,
      repResults: sessionData.repResults,
      totalScore,
      avgRepTime,
      fastestRepTime,
      slowestRepTime,
      totalWorkoutTime: sessionData.totalWorkoutTime || 0,
      bestStreak,
      successRate,
      completedAt: new Date(),
      ...(sessionData.planDayId ? { planDayId: sessionData.planDayId } : {}),
    });

    const savedSession = await this.drillSessionRepository.save(session);

    // Update user progress (already fetched at the start, reuse it)
    progress.totalPoints += totalScore;
    progress.currentLevel = Math.floor(progress.totalPoints / 2000) + 1;
    progress.drillsCompleted += 1;
    // Track perfect drills (all reps correct)
    if (correctReps === sessionData.totalReps && sessionData.repsCompleted === sessionData.totalReps) {
      progress.perfectDrills += 1;
    }
    progress.totalRepsCompleted += sessionData.repsCompleted;
    progress.totalCorrectReps += correctReps;

    // Update streak
    const lastRepResult =
      sessionData.repResults[sessionData.repResults.length - 1];
    if (lastRepResult && lastRepResult.completedCorrectly) {
      progress.currentStreak += 1;
      if (progress.currentStreak > progress.bestStreak) {
        progress.bestStreak = progress.currentStreak;
      }
    } else {
      progress.currentStreak = 0;
    }

    progress.lastWorkoutAt = new Date();

    // Only add to global completedDrillIds if NOT in plan context
    if (!isPlanContext) {
      if (!progress.completedDrillIds) {
        progress.completedDrillIds = [];
      }
      progress.completedDrillIds.push(sessionData.drillId);
    }

    const updatedProgress = await this.userProgressRepository.save(progress);

    return {
      session: Array.isArray(savedSession) ? savedSession[0] : savedSession,
      progress: Array.isArray(updatedProgress)
        ? updatedProgress[0]
        : updatedProgress,
      alreadyCompleted: false,
    };
  }

  // Handle goal drill sessions
  private async _handleGoalDrillSession(
    userId: string,
    sessionData: CompleteDrillSessionDto,
    progress: UserProgressEntity,
    isPlanContext: boolean,
  ): Promise<{ session?: DrillSessionEntity; progress: UserProgressEntity; alreadyCompleted: boolean; alreadyCompletedInSession?: boolean }> {
    // Validate required fields for goal drills
    if (sessionData.totalAttempts === undefined || sessionData.totalAttempts === 0) {
      throw new Error('At least one attempt is required for goal drills');
    }

    const totalScore = sessionData.totalPoints || 0;
    const goalsScored = sessionData.goalsScored || 0;
    const successRate = sessionData.accuracy || 0;

    // For goal drills, we'll store the data in a simplified format
    // Create a mock repResults structure for compatibility with existing schema
    const mockRepResults: RepResult[] = [];
    if (sessionData.zoneBreakdown) {
      // Convert zone breakdown to rep-like structure for storage
      Object.entries(sessionData.zoneBreakdown).forEach(([zone, count]) => {
        for (let i = 0; i < count; i++) {
          mockRepResults.push({
            repNumber: mockRepResults.length + 1,
            completedCorrectly: zone !== 'missed',
            repTime: 0, // Goal drills don't have rep times
            pointsEarned: zone === 'left' || zone === 'right' ? 2 : zone === 'center' ? 1 : 0,
          });
        }
      });
    }

    // Create drill session record for goal drill
    const session = this.drillSessionRepository.create({
      userId,
      drillId: sessionData.drillId,
      totalReps: sessionData.totalAttempts || 0,
      repsCompleted: sessionData.totalAttempts || 0,
      repResults: mockRepResults,
      totalScore,
      avgRepTime: 0,
      fastestRepTime: 0,
      slowestRepTime: 0,
      totalWorkoutTime: sessionData.sessionDurationSeconds || 0,
      bestStreak: goalsScored, // Use goals scored as streak for goal drills
      successRate,
      completedAt: new Date(),
      ...(sessionData.planDayId ? { planDayId: sessionData.planDayId } : {}),
    });

    const savedSession = await this.drillSessionRepository.save(session);

    // Update user progress
    progress.totalPoints += totalScore;
    progress.currentLevel = Math.floor(progress.totalPoints / 2000) + 1;
    progress.drillsCompleted += 1;
    // Track perfect drills (100% accuracy for goal drills)
    if (successRate === 100 && goalsScored > 0) {
      progress.perfectDrills += 1;
    }
    progress.totalRepsCompleted += sessionData.totalAttempts || 0;
    progress.totalCorrectReps += goalsScored;

    // Update streak based on goals scored
    if (goalsScored > 0) {
      progress.currentStreak += goalsScored;
      if (progress.currentStreak > progress.bestStreak) {
        progress.bestStreak = progress.currentStreak;
      }
    } else {
      progress.currentStreak = 0;
    }

    progress.lastWorkoutAt = new Date();

    // Only add to global completedDrillIds if NOT in session or plan context
    if (!sessionData.sessionId && !isPlanContext) {
      if (!progress.completedDrillIds) {
        progress.completedDrillIds = [];
      }
      progress.completedDrillIds.push(sessionData.drillId);
    }

    const updatedProgress = await this.userProgressRepository.save(progress);

    // If in session context (not plan context), update session progress
    if (sessionData.sessionId && !isPlanContext) {
      let sessionProgress = await this.userSessionProgressRepository.findOne({
        where: { userId, sessionId: sessionData.sessionId },
      });

      if (!sessionProgress) {
        sessionProgress = this.userSessionProgressRepository.create({
          userId,
          sessionId: sessionData.sessionId,
          completedDrillIds: [],
          lastAccessedAt: new Date(),
        });
      }

      // Add drill to session-specific completed drills
      if (!sessionProgress.completedDrillIds) {
        sessionProgress.completedDrillIds = [];
      }
      if (!sessionProgress.completedDrillIds.includes(sessionData.drillId)) {
        sessionProgress.completedDrillIds.push(sessionData.drillId);
      }
      sessionProgress.lastAccessedAt = new Date();
      await this.userSessionProgressRepository.save(sessionProgress);
    }

    return {
      session: Array.isArray(savedSession) ? savedSession[0] : savedSession,
      progress: Array.isArray(updatedProgress)
        ? updatedProgress[0]
        : updatedProgress,
      alreadyCompleted: false,
      alreadyCompletedInSession: false,
    };
  }

  // Get user's drill history
  async getDrillHistory(userId: string, limit = 10): Promise<DrillSessionEntity[]> {
    return this.drillSessionRepository.find({
      where: { userId },
      order: { completedAt: 'DESC' },
      take: limit,
    });
  }
}
