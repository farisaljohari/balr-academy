import { AbstractDto } from '../../abstract/dtos';
import { MotivationNotificationLogEntity } from '../entities/motivation-notification-log.entity';

export class MotivationNotificationLogDto extends AbstractDto {
  userId: string;
  contentId: string;
  ruleType: string;
  notificationId: string;

  constructor(entity: MotivationNotificationLogEntity) {
    super(entity);
    this.userId = entity.userId;
    this.contentId = entity.contentId;
    this.ruleType = entity.ruleType;
    this.notificationId = entity.notificationId;
  }
}
