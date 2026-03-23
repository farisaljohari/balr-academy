import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsString,
  IsNotEmpty,
  IsOptional,
  IsNumber,
  IsBoolean,
  IsArray,
  IsIn,
} from 'class-validator';

export class CreateDrillDto {
  @ApiProperty()
  @IsString()
  @IsNotEmpty()
  categoryId: string;

  @ApiProperty()
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty()
  @IsString()
  @IsNotEmpty()
  image: string;

  @ApiProperty()
  @IsString()
  @IsNotEmpty()
  videoUrl: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  touches?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  reps?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  time?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsIn(['min', 'sec', 'hour'])
  timeUnit?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  distanceFeet?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  distanceMeters?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  level?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  ageGroup?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsArray()
  improves?: string[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsArray()
  equipment?: string[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  sortOrder?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  showTitle?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsIn(['with_timer', 'without_timer', 'goal'])
  drillType?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  timerPerRep?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  breakTimeBetweenReps?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsIn(['normal', 'left_right_feet', 'left_right_both_feet'])
  drillSubtype?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  numberOfShoots?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  targetGoals?: number;
}
