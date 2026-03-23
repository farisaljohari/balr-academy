import { IsArray, IsIn, IsNumber, IsOptional, IsString } from 'class-validator';

export class CreateTrainingPlanDto {
  @IsNumber()
  @IsIn([30, 45, 60])
  durationDays: number;

  @IsNumber()
  @IsIn([1, 2, 3, 4])
  daysPerWeek: number;

  @IsArray()
  @IsString({ each: true })
  preferredDays: string[]; // e.g. ['Monday', 'Wednesday', 'Friday']

  @IsString()
  @IsIn(['Beginner', 'Advanced'])
  level: string;

  @IsOptional()
  @IsString()
  startDate?: string; // ISO date string, defaults to tomorrow
}
