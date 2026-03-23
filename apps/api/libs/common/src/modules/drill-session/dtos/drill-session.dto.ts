import { RepResult } from '../entities/drill-session.entity';

export class DrillSessionDto {
  uuid: string;
  userId: string;
  drillId: string;
  totalReps: number;
  repsCompleted: number;
  repResults: RepResult[];
  totalScore: number;
  perfectDrillBonus?: number;
  avgRepTime?: number;
  fastestRepTime?: number;
  slowestRepTime?: number;
  totalWorkoutTime: number;
  bestStreak?: number;
  successRate: number;
  completedAt: Date;
  createdAt: Date;
  updatedAt: Date;
}

export class CompleteDrillSessionDto {
  drillId: string;
  drillType?: string; // 'goal', 'with_timer', 'without_timer'
  sessionId?: string; // Optional: session context for isolated session progress
  planDayId?: string; // Optional: plan day context for isolated plan execution
  // For regular drills
  totalReps?: number;
  repsCompleted?: number;
  repResults?: RepResult[];
  totalWorkoutTime?: number; // Total seconds
  // For goal drills
  goalsScored?: number;
  missedShots?: number;
  totalAttempts?: number;
  totalPoints?: number;
  accuracy?: number;
  zoneBreakdown?: { [key: string]: number };
  sessionDurationSeconds?: number;
}
