import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { DeviceTokenDto } from '../dtos/device-token.dto';

@Entity({ name: 'device_token' })
@Index(['userId', 'isActive'])
export class DeviceTokenEntity extends AbstractEntity<DeviceTokenDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ nullable: false, unique: true })
  public token: string;

  @Column({ nullable: false })
  public platform: string; // 'ios' | 'android'

  @Column({ type: 'boolean', default: true, name: 'is_active' })
  public isActive: boolean;

  constructor(partial: Partial<DeviceTokenEntity>) {
    super();
    Object.assign(this, partial);
  }
}
