import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { SessionPlanDto } from '../dtos/session-plan.dto';

@Entity({ name: 'session_plan' })
export class SessionPlanEntity extends AbstractEntity<SessionPlanDto> {
  @Column({ nullable: false })
  public name: string;

  @Column({ type: 'text', nullable: false })
  public image: string; // base64 encoded image

  @Column({ nullable: false, default: 'Beginner' })
  public level: string; // 'Beginner' or 'Advanced'

  constructor(partial: Partial<SessionPlanEntity>) {
    super();
    Object.assign(this, partial);
  }
}

