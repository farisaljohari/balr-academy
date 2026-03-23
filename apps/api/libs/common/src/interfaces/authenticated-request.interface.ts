import { Request } from 'express';
import { UserRole } from '../constants/role.enum';

export interface JwtPayloadUser {
  email: string;
  userUuid: string;
  uuid: string;
  sessionId: string;
  role?: UserRole;
}

export interface AuthenticatedRequest extends Request {
  user: JwtPayloadUser;
}
