import { AbstractDto } from '../../abstract/dtos';
import { DeviceTokenEntity } from '../entities/device-token.entity';

export class DeviceTokenDto extends AbstractDto {
  userId: string;
  token: string;
  platform: string;
  isActive: boolean;

  constructor(entity: DeviceTokenEntity) {
    super(entity);
    this.userId = entity.userId;
    this.token = entity.token;
    this.platform = entity.platform;
    this.isActive = entity.isActive;
  }
}
