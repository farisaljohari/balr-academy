import { BadRequestException, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as argon2 from 'argon2';
import { HelperHashService } from '../../helper/services';
import { UserRepository } from '../../../../common/src/modules/user/repositories';
import { UserSessionRepository } from '../../../../common/src/modules/session/repositories/session.repository';
import { UserSessionEntity } from '../../../../common/src/modules/session/entities';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class AuthService {
  constructor(
    private jwtService: JwtService,
    private readonly userRepository: UserRepository,
    private readonly sessionRepository: UserSessionRepository,
    private readonly helperHashService: HelperHashService,
    private readonly configService: ConfigService,
  ) {}

  async validateUser(email: string, pass: string): Promise<any> {
    const user = await this.userRepository.findOne({
      where: {
        email,
      },
    });

    if (user) {
      let passwordMatch = false;

      // Check if password starts with $argon2 (argon2 hash) or $2 (bcrypt hash)
      if (user.password.startsWith('$argon2')) {
        // Use argon2 for super admin
        try {
          passwordMatch = await argon2.verify(user.password, pass);
        } catch {
          passwordMatch = false;
        }
      } else {
        // Use bcrypt for regular users
        passwordMatch = await this.helperHashService.bcryptCompare(
          pass,
          user.password,
        );
      }

      if (!user.isUserVerified && passwordMatch) {
        throw new BadRequestException('User is not verified');
      } else if (passwordMatch) {
        const { ...result } = user;
        return result;
      }
    }
    return null;
  }

  async createSession(data): Promise<UserSessionEntity> {
    return await this.sessionRepository.save(data);
  }

  async getTokens(payload) {
    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(payload, {
        secret: this.configService.get<string>('JWT_SECRET'),
        expiresIn: '1h', // 1 hour
      }),
      this.jwtService.signAsync(payload, {
        secret: this.configService.get<string>('JWT_SECRET'),
        expiresIn: '7d', // 7 days
      }),
    ]);

    return {
      accessToken,
      refreshToken,
    };
  }

  async login(user: any) {
    const payload = {
      email: user.email,
      userId: user.userId,
      uuid: user.uuid,
      sessionId: user.sessionId,
      role: user.role,
    };

    const tokens = await this.getTokens(payload);
    // Store refresh token in session instead of user
    await this.updateSessionRefreshToken(user.sessionId, tokens.refreshToken);
    return tokens;
  }

  async updateSessionRefreshToken(sessionId: string, refreshToken: string) {
    const hashedRefreshToken = await this.hashData(refreshToken);
    await this.sessionRepository.update(
      { uuid: sessionId },
      {
        refreshToken: hashedRefreshToken,
      },
    );
  }

  hashData(data: string) {
    return argon2.hash(data);
  }
}
