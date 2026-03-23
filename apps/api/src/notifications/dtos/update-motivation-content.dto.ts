import { IsOptional, IsString, IsBoolean, IsIn, MaxLength } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

export class UpdateMotivationContentDto {
  @ApiPropertyOptional({ description: 'Motivation notification title' })
  @IsOptional()
  @IsString()
  @MaxLength(100)
  title?: string;

  @ApiPropertyOptional({ description: 'Motivation notification body' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  body?: string;

  @ApiPropertyOptional({ description: 'Rule type this content belongs to', enum: ['inactivity', 'periodic'] })
  @IsOptional()
  @IsString()
  @IsIn(['inactivity', 'periodic'])
  ruleType?: string;

  @ApiPropertyOptional({ description: 'Whether this content is active' })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
