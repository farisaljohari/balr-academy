export class CreateSessionPlanDto {
  name: string;
  image: string;
  level?: string; // Optional, defaults to 'Beginner'
  drills: Array<{ drillId: string; order: number }>;
}

