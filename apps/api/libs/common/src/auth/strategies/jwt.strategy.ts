import { ConfigService } from '@nestjs/config';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { PassportStrategy } from '@nestjs/passport';
import { Injectable, UnauthorizedException } from '@nestjs/common';
import { AuthInterface } from '../interfaces/auth.interface';
import { UserSessionRepository } from '../../modules/session/repositories/session.repository';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy, 'jwt') {
  constructor(
    private readonly configService: ConfigService,
    private readonly sessionRepository: UserSessionRepository,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get('JWT_SECRET'),
    });
  }

  async validate(payload: AuthInterface) {
    // Validate session is still active
    if (payload.sessionId) {
      const session = await this.sessionRepository.findOne({
        where: { uuid: payload.sessionId },
      });

      if (!session || session.isLoggedOut) {
        throw new UnauthorizedException('Session is no longer valid. Please login again.');
      }
    }

    return {
      email: payload.email,
      userUuid: payload.uuid,
      uuid: payload.uuid,
      sessionId: payload.sessionId,
      role: payload.role, // Include role for RolesGuard
    };
  }
}
