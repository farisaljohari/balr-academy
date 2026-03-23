import { IsNotEmpty, IsString, IsIn } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class RegisterDeviceTokenDto {
  @ApiProperty({ description: 'FCM device token' })
  @IsNotEmpty()
  @IsString()
  token: string;

  @ApiProperty({ description: 'Device platform', enum: ['ios', 'android'] })
  @IsNotEmpty()
  @IsIn(['ios', 'android'])
  platform: string;
}
