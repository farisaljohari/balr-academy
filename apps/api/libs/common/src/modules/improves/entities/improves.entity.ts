import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { ImprovesDto } from '../dtos/improves.dto';

@Entity({ name: 'improves' })
export class ImprovesEntity extends AbstractEntity<ImprovesDto> {
  @Column({ nullable: false, unique: true })
  public name: string;

  @Column({ nullable: true })
  public icon: string; // Optional icon name or emoji

  constructor(partial: Partial<ImprovesEntity>) {
    super();
    Object.assign(this, partial);
  }
}
