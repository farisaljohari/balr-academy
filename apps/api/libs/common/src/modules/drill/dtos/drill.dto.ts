export class DrillDto {
  uuid: string;
  categoryId: string;
  title: string;
  image: string;
  videoUrl?: string;
  touches?: string;
  reps?: string;
  time?: string;
  timeUnit?: string; // 'min', 'sec', 'hour'
  distanceFeet?: number;
  distanceMeters?: number;
  level: string;
  ageGroup: string;
  improves: string[];
  equipment: any[];
  showTitle?: boolean;
  drillType?: string; // 'with_timer', 'without_timer', 'goal'
  timerPerRep?: number; // Timer per rep in seconds (for 'with_timer' type)
  breakTimeBetweenReps?: number; // Break time in seconds (default 10, for 'with_timer' and 'without_timer')
  drillSubtype?: string; // 'normal', 'left_right_feet', 'left_right_both_feet'
  numberOfShoots?: number; // Number of shoots/shots (for 'goal' drill type)
  targetGoals?: number; // Number of goals required to complete (for 'goal' drill type)
  createdAt: Date;
  updatedAt: Date;
}
