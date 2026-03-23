import { Column, Entity, ManyToOne, JoinColumn, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { PlanEventDto } from '../dtos/plan-event.dto';
import { TrainingPlanEntity } from './training-plan.entity';

@Entity({ name: 'plan_event' })
@Index(['userId', 'date'])
export class PlanEventEntity extends AbstractEntity<PlanEventDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ nullable: true, name: 'plan_id' })
  public planId: string;

  @ManyToOne(() => TrainingPlanEntity)
  @JoinColumn({ name: 'plan_id' })
  public plan: TrainingPlanEntity;

  @Column({ nullable: false })
  public title: string;

  @Column({ type: 'date', nullable: false })
  public date: Date;

  @Column({ type: 'text', nullable: true })
  public note: string;

  @Column({ nullable: true })
  public color: string; // hex color

  constructor(partial: Partial<PlanEventEntity>) {
    super();
    Object.assign(this, partial);
  }
}
