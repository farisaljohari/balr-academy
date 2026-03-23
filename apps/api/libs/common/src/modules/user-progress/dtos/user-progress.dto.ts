export class UserProgressDto {
  uuid: string;
  userId: string;
  totalPoints: number;
  currentLevel: number;
  drillsCompleted: number;
  perfectDrills: number;
  currentStreak: number;
  bestStreak: number;
  totalRepsCompleted: number;
  totalCorrectReps: number;
  lastWorkoutAt: Date;
  createdAt: Date;
  updatedAt: Date;

  // Calculated fields
  pointsToNextLevel?: number; // 2000 - (totalPoints % 2000)
  successRate?: number; // (totalCorrectReps / totalRepsCompleted) * 100
  levelProgress?: number; // (totalPoints % 2000) / 2000 * 100
}
