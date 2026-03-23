export class TrainingPlanDayDto {
  uuid: string;
  planId: string;
  sessionId: string;
  date: Date;
  dayOrder: number;
  isCompleted: boolean;
  completedAt: Date;
  createdAt: Date;
  updatedAt: Date;
}
