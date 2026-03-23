import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateSettingDto {
  @ApiProperty({ description: 'Setting key', example: 'default_reminder_time' })
  @IsNotEmpty()
  @IsString()
  key: string;

  @ApiProperty({ description: 'Setting value', example: '08:00' })
  @IsNotEmpty()
  @IsString()
  value: string;
}
