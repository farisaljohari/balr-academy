import { AbstractDto } from '../../abstract/dtos';
import { NotificationEntity } from '../entities/notification.entity';

export class NotificationDto extends AbstractDto {
  userId: string;
  type: string;
  title: string;
  body: string;
  referenceType: string;
  referenceId: string;
  isRead: boolean;
  isSent: boolean;
  scheduledAt: Date;
  sentAt: Date;

  constructor(entity: NotificationEntity) {
    super(entity);
    this.userId = entity.userId;
    this.type = entity.type;
    this.title = entity.title;
    this.body = entity.body;
    this.referenceType = entity.referenceType;
    this.referenceId = entity.referenceId;
    this.isRead = entity.isRead;
    this.isSent = entity.isSent;
    this.scheduledAt = entity.scheduledAt;
    this.sentAt = entity.sentAt;
  }
}
