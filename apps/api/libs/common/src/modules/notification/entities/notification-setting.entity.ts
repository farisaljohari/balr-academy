import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { NotificationSettingDto } from '../dtos/notification-setting.dto';

@Entity({ name: 'notification_setting' })
export class NotificationSettingEntity extends AbstractEntity<NotificationSettingDto> {
  @Column({ nullable: false, unique: true })
  public key: string;

  @Column({ nullable: false })
  public value: string;

  constructor(partial: Partial<NotificationSettingEntity>) {
    super();
    Object.assign(this, partial);
  }
}
