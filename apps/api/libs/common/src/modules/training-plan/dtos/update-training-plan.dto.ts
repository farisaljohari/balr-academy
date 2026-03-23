import { IsArray, IsIn, IsNumber, IsOptional, IsString } from 'class-validator';

export class UpdateTrainingPlanDto {
  @IsOptional()
  @IsNumber()
  @IsIn([30, 45, 60])
  durationDays?: number;

  @IsOptional()
  @IsNumber()
  @IsIn([1, 2, 3, 4])
  daysPerWeek?: number;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  preferredDays?: string[]; // e.g. ['Monday', 'Wednesday', 'Friday']
}
