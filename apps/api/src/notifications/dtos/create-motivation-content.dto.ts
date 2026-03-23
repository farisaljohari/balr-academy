import { IsNotEmpty, IsString, IsIn, MaxLength } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateMotivationContentDto {
  @ApiProperty({ description: 'Motivation notification title', example: 'Time to Train!' })
  @IsNotEmpty()
  @IsString()
  @MaxLength(100)
  title: string;

  @ApiProperty({ description: 'Motivation notification body', example: 'Champions are made when no one is watching. Get back on the pitch!' })
  @IsNotEmpty()
  @IsString()
  @MaxLength(500)
  body: string;

  @ApiProperty({ description: 'Rule type this content belongs to', example: 'inactivity', enum: ['inactivity', 'periodic'] })
  @IsNotEmpty()
  @IsString()
  @IsIn(['inactivity', 'periodic'])
  ruleType: string;
}
