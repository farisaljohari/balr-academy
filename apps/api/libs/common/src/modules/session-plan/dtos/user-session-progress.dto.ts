export class UserSessionProgressDto {
  uuid: string;
  userId: string;
  sessionId: string;
  completedDrillIds: string[];
  lastAccessedAt: Date;
  createdAt: Date;
  updatedAt: Date;
}

