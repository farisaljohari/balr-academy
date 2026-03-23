import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { UserProgressDto } from '../dtos/user-progress.dto';

@Entity({ name: 'user_progress' })
export class UserProgressEntity extends AbstractEntity<UserProgressDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ type: 'int', default: 0, name: 'total_points' })
  public totalPoints: number; // Total accumulated points

  @Column({ type: 'int', default: 1, name: 'current_level' })
  public currentLevel: number; // Calculated: floor(totalPoints / 2000) + 1

  @Column({ type: 'int', default: 0, name: 'drills_completed' })
  public drillsCompleted: number; // Total drills finished

  @Column({ type: 'int', default: 0, name: 'perfect_drills' })
  public perfectDrills: number; // Drills with 100% correct reps

  @Column({ type: 'int', default: 0, name: 'current_streak' })
  public currentStreak: number; // Consecutive correct reps across drills

  @Column({ type: 'int', default: 0, name: 'best_streak' })
  public bestStreak: number; // Highest streak ever

  @Column({ type: 'int', default: 0, name: 'total_reps_completed' })
  public totalRepsCompleted: number;

  @Column({ type: 'int', default: 0, name: 'total_correct_reps' })
  public totalCorrectReps: number;

  @Column({ type: 'timestamp', nullable: true, name: 'last_workout_at' })
  public lastWorkoutAt: Date;

  @Column({ type: 'text', array: true, default: '{}', name: 'completed_drill_ids' })
  public completedDrillIds: string[]; // Array of drill UUIDs that have been completed

  constructor(partial: Partial<UserProgressEntity>) {
    super();
    Object.assign(this, partial);
  }
}
