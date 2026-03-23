import { Column, Entity, ManyToOne, JoinColumn, Unique, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { SessionDrillDto } from '../dtos/session-drill.dto';
import { SessionPlanEntity } from './session-plan.entity';
import { DrillEntity } from '../../drill/entities/drill.entity';

@Entity({ name: 'session_drill' })
@Unique(['sessionId', 'drillId'])
@Index(['sessionId', 'order'])
export class SessionDrillEntity extends AbstractEntity<SessionDrillDto> {
  @Column({ nullable: false, name: 'session_id' })
  public sessionId: string;

  @ManyToOne(() => SessionPlanEntity)
  @JoinColumn({ name: 'session_id' })
  public session: SessionPlanEntity;

  @Column({ nullable: false, name: 'drill_id' })
  public drillId: string;

  @ManyToOne(() => DrillEntity)
  @JoinColumn({ name: 'drill_id' })
  public drill: DrillEntity;

  @Column({ type: 'int', nullable: false })
  public order: number; // Sequence order (1, 2, 3, ...)

  constructor(partial: Partial<SessionDrillEntity>) {
    super();
    Object.assign(this, partial);
  }
}

