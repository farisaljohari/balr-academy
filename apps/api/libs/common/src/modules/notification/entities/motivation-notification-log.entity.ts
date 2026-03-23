import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { MotivationNotificationLogDto } from '../dtos/motivation-notification-log.dto';

@Entity({ name: 'motivation_notification_log' })
@Index(['userId', 'createdAt'])
@Index(['userId', 'contentId'])
export class MotivationNotificationLogEntity extends AbstractEntity<MotivationNotificationLogDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ type: 'uuid', nullable: false, name: 'content_id' })
  public contentId: string;

  @Column({ nullable: false, name: 'rule_type' })
  public ruleType: string; // 'inactivity' | 'periodic'

  @Column({ type: 'uuid', nullable: true, name: 'notification_id' })
  public notificationId: string;

  constructor(partial: Partial<MotivationNotificationLogEntity>) {
    super();
    Object.assign(this, partial);
  }
}
