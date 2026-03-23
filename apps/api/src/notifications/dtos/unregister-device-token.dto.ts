import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UnregisterDeviceTokenDto {
  @ApiProperty({ description: 'FCM device token to unregister' })
  @IsNotEmpty()
  @IsString()
  token: string;
}
