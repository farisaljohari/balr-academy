import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { SessionDto } from '../dtos/session.dto';

@Entity({ name: 'userSession' })
@Index(['uuid', 'isLoggedOut']) // Composite index for fast session validation
@Index(['userId', 'isLoggedOut']) // Composite index for user's active sessions
export class UserSessionEntity extends AbstractEntity<SessionDto> {
  @Column({
    type: 'uuid',
    default: () => 'gen_random_uuid()',
    nullable: false,
  })
  public uuid: string;

  @Column({
    nullable: false,
  })
  userId: string;

  @Column({
    nullable: false,
  })
  public loginTime: Date;

  @Column({
    nullable: false,
  })
  public isLoggedOut: boolean;

  @Column({
    nullable: true,
  })
  public userAgent?: string;

  @Column({
    nullable: true,
  })
  public ipAddress?: string;

  @Column({
    nullable: true,
  })
  public deviceType?: string; // 'mobile', 'tablet', 'desktop'

  @Column({
    nullable: true,
  })
  public browser?: string; // 'Chrome', 'Safari', 'Firefox', etc.

  @Column({
    nullable: true,
  })
  public os?: string; // 'iOS', 'Android', 'Windows', 'macOS', etc.

  @Column({
    nullable: true,
    name: 'refresh_token',
  })
  public refreshToken?: string; // Hashed refresh token for this session

  constructor(partial: Partial<UserSessionEntity>) {
    super();
    Object.assign(this, partial);
  }
}
