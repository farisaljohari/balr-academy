import { IsOptional, IsString } from 'class-validator';

export class CreatePlanEventDto {
  @IsString()
  title: string;

  @IsString()
  date: string; // ISO date string

  @IsOptional()
  @IsString()
  note?: string;

  @IsOptional()
  @IsString()
  color?: string; // hex color
}
