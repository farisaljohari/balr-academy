import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { NotificationDto } from '../dtos/notification.dto';

@Entity({ name: 'notification' })
@Index(['userId', 'isRead'])
@Index(['scheduledAt', 'isSent'])
export class NotificationEntity extends AbstractEntity<NotificationDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ nullable: false })
  public type: string; // 'training_day_reminder' | 'event_reminder' | 'manual'

  @Column({ nullable: false })
  public title: string;

  @Column({ type: 'text', nullable: false })
  public body: string;

  @Column({ nullable: true, name: 'reference_type' })
  public referenceType: string; // 'training_plan_day' | 'plan_event' | null

  @Column({ type: 'uuid', nullable: true, name: 'reference_id' })
  public referenceId: string;

  @Column({ type: 'boolean', default: false, name: 'is_read' })
  public isRead: boolean;

  @Column({ type: 'boolean', default: false, name: 'is_sent' })
  public isSent: boolean;

  @Column({ type: 'boolean', default: false, name: 'is_cancelled' })
  public isCancelled: boolean;

  @Column({ type: 'timestamp', nullable: false, name: 'scheduled_at' })
  public scheduledAt: Date;

  @Column({ type: 'timestamp', nullable: true, name: 'sent_at' })
  public sentAt: Date;

  constructor(partial: Partial<NotificationEntity>) {
    super();
    Object.assign(this, partial);
  }
}
