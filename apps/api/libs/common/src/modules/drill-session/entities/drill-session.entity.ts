import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { DrillSessionDto } from '../dtos/drill-session.dto';

@Entity({ name: 'drill_session' })
export class DrillSessionEntity extends AbstractEntity<DrillSessionDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ nullable: false, name: 'drill_id' })
  public drillId: string;

  @Column({ type: 'int', nullable: false, name: 'total_reps' })
  public totalReps: number; // Total reps in drill

  @Column({ type: 'int', nullable: false, name: 'reps_completed' })
  public repsCompleted: number; // Reps actually completed

  @Column({ type: 'simple-json', nullable: false, name: 'rep_results' })
  public repResults: RepResult[]; // Array of individual rep results

  @Column({ type: 'int', nullable: false, name: 'total_score' })
  public totalScore: number; // Net points earned (+50 per correct, -50 per incorrect)

  @Column({ type: 'int', nullable: true, name: 'perfect_drill_bonus' })
  public perfectDrillBonus: number; // +100 if all reps correct

  @Column({ type: 'float', nullable: true, name: 'avg_rep_time' })
  public avgRepTime: number; // Average seconds per rep

  @Column({ type: 'float', nullable: true, name: 'fastest_rep_time' })
  public fastestRepTime: number;

  @Column({ type: 'float', nullable: true, name: 'slowest_rep_time' })
  public slowestRepTime: number;

  @Column({ type: 'int', nullable: false, name: 'total_workout_time' })
  public totalWorkoutTime: number; // Total seconds including breaks

  @Column({ type: 'int', nullable: true, name: 'best_streak' })
  public bestStreak: number; // Best consecutive correct reps in this session

  @Column({ type: 'float', nullable: false, name: 'success_rate' })
  public successRate: number; // Percentage of correct reps

  @Column({ type: 'timestamp', nullable: false, name: 'completed_at' })
  public completedAt: Date;

  @Column({ nullable: true, name: 'plan_day_id' })
  public planDayId: string;

  constructor(partial: Partial<DrillSessionEntity>) {
    super();
    Object.assign(this, partial);
  }
}

export interface RepResult {
  repNumber: number;
  completedCorrectly: boolean;
  repTime: number; // Seconds
  pointsEarned: number; // +50 or -50
}
