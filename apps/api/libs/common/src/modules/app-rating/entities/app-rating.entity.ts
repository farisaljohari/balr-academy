import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';

@Entity({ name: 'app_rating' })
@Index(['userId', 'createdAt'])
export class AppRatingEntity extends AbstractEntity {
  @Column({ type: 'uuid', name: 'user_id', nullable: false })
  public userId: string;

  @Column({ type: 'int', nullable: false })
  public rating: number; // 1-5

  @Column({ type: 'text', nullable: true })
  public review: string;

  @Column({ type: 'varchar', nullable: true, name: 'app_version' })
  public appVersion: string;

  @Column({ type: 'varchar', nullable: true })
  public platform: string; // ios | android

  constructor(partial: Partial<AppRatingEntity>) {
    super();
    Object.assign(this, partial);
  }
}
