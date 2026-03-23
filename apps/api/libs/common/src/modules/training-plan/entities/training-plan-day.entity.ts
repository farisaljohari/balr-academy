import { Column, Entity, ManyToOne, JoinColumn, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { TrainingPlanDayDto } from '../dtos/training-plan-day.dto';
import { TrainingPlanEntity } from './training-plan.entity';
import { SessionPlanEntity } from '../../session-plan/entities/session-plan.entity';

@Entity({ name: 'training_plan_day' })
@Index(['planId', 'date'])
export class TrainingPlanDayEntity extends AbstractEntity<TrainingPlanDayDto> {
  @Column({ nullable: false, name: 'plan_id' })
  public planId: string;

  @ManyToOne(() => TrainingPlanEntity)
  @JoinColumn({ name: 'plan_id' })
  public plan: TrainingPlanEntity;

  @Column({ nullable: true, name: 'session_id' })
  public sessionId: string;

  @ManyToOne(() => SessionPlanEntity)
  @JoinColumn({ name: 'session_id' })
  public session: SessionPlanEntity;

  @Column({ type: 'date', nullable: false })
  public date: Date;

  @Column({ type: 'int', nullable: false, name: 'day_order' })
  public dayOrder: number; // 1, 2, 3 … N

  @Column({ type: 'simple-array', nullable: false, default: '', name: 'completed_drill_ids' })
  public completedDrillIds: string[];

  @Column({ type: 'boolean', default: false, name: 'is_completed' })
  public isCompleted: boolean;

  @Column({ type: 'timestamp', nullable: true, name: 'completed_at' })
  public completedAt: Date;

  constructor(partial: Partial<TrainingPlanDayEntity>) {
    super();
    Object.assign(this, partial);
  }
}
