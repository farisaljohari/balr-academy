import { IsBoolean, IsOptional } from 'class-validator';

export class NotificationPreferencesDto {
  @IsOptional()
  @IsBoolean()
  notifyTrainingReminders?: boolean;

  @IsOptional()
  @IsBoolean()
  notifyEventReminders?: boolean;

  @IsOptional()
  @IsBoolean()
  notifyMotivation?: boolean;
}
