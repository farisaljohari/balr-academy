import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { MotivationContentDto } from '../dtos/motivation-content.dto';

@Entity({ name: 'motivation_content' })
export class MotivationContentEntity extends AbstractEntity<MotivationContentDto> {
  @Column({ nullable: false })
  public title: string;

  @Column({ type: 'text', nullable: false })
  public body: string;

  @Column({ nullable: false, name: 'rule_type' })
  public ruleType: string; // 'inactivity' | 'periodic'

  @Column({ type: 'boolean', default: true, name: 'is_active' })
  public isActive: boolean;

  constructor(partial: Partial<MotivationContentEntity>) {
    super();
    Object.assign(this, partial);
  }
}
