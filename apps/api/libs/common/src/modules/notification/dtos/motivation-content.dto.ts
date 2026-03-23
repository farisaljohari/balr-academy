import { AbstractDto } from '../../abstract/dtos';
import { MotivationContentEntity } from '../entities/motivation-content.entity';

export class MotivationContentDto extends AbstractDto {
  title: string;
  body: string;
  ruleType: string;
  isActive: boolean;

  constructor(entity: MotivationContentEntity) {
    super(entity);
    this.title = entity.title;
    this.body = entity.body;
    this.ruleType = entity.ruleType;
    this.isActive = entity.isActive;
  }
}
