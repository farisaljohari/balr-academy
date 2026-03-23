export class UpdateSessionPlanDto {
  name?: string;
  image?: string;
  level?: string; // 'Beginner' or 'Advanced'
  drills?: Array<{ drillId: string; order: number }>;
}

