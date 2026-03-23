import { AbstractDto } from '../../abstract/dtos';
import { NotificationSettingEntity } from '../entities/notification-setting.entity';

export class NotificationSettingDto extends AbstractDto {
  key: string;
  value: string;

  constructor(entity: NotificationSettingEntity) {
    super(entity);
    this.key = entity.key;
    this.value = entity.value;
  }
}
