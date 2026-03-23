import { UserRole } from '../../constants/role.enum';

export class AuthInterface {
  email: string;
  userId: number;
  uuid: string;
  sessionId: string;
  id: number;
  role?: UserRole;
}
