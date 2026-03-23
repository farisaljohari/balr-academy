import { Column, Entity, OneToMany } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { DrillCategoryDto } from '../dtos/drill-category.dto';

@Entity({ name: 'drill_category' })
export class DrillCategoryEntity extends AbstractEntity<DrillCategoryDto> {
  @Column({ nullable: false })
  public title: string;

  @Column({ type: 'text', nullable: false })
  public image: string; // base64 encoded image

  constructor(partial: Partial<DrillCategoryEntity>) {
    super();
    Object.assign(this, partial);
  }
}
