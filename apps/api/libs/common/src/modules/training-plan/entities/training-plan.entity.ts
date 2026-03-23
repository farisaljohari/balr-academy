import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { TrainingPlanDto } from '../dtos/training-plan.dto';

@Entity({ name: 'training_plan' })
export class TrainingPlanEntity extends AbstractEntity<TrainingPlanDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ type: 'int', nullable: false, name: 'duration_days' })
  public durationDays: number; // 30, 45, or 60

  @Column({ type: 'int', nullable: false, name: 'days_per_week' })
  public daysPerWeek: number; // 1, 2, 3, or 4

  @Column({ type: 'simple-array', nullable: false, name: 'preferred_days' })
  public preferredDays: string[]; // e.g. ['Monday', 'Wednesday', 'Friday']

  @Column({ nullable: false, default: 'Beginner' })
  public level: string; // 'Beginner' or 'Advanced'

  @Column({ type: 'date', nullable: false, name: 'start_date' })
  public startDate: Date;

  @Column({ type: 'date', nullable: false, name: 'end_date' })
  public endDate: Date;

  @Column({ nullable: false, default: 'active' })
  public status: string; // 'active', 'completed', 'paused'

  constructor(partial: Partial<TrainingPlanEntity>) {
    super();
    Object.assign(this, partial);
  }
}
