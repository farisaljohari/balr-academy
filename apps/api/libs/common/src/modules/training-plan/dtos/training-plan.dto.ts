export class TrainingPlanDto {
  uuid: string;
  userId: string;
  durationDays: number;
  daysPerWeek: number;
  preferredDays: string[];
  level: string;
  startDate: Date;
  endDate: Date;
  status: string;
  createdAt: Date;
  updatedAt: Date;
}
