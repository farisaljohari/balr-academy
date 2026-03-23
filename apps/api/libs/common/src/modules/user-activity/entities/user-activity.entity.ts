import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { UserActivityDto } from '../dtos/user-activity.dto';

export enum ActivityType {
  LOGIN = 'LOGIN',
  LOGOUT = 'LOGOUT',
  LOGOUT_ALL_DEVICES = 'LOGOUT_ALL_DEVICES',
  APP_OPEN = 'APP_OPEN',
  DRILL_VIEWED = 'DRILL_VIEWED',
  DRILL_COMPLETED = 'DRILL_COMPLETED',
  CATEGORY_VIEWED = 'CATEGORY_VIEWED',
  PASSWORD_CHANGED = 'PASSWORD_CHANGED',
  PROFILE_UPDATED = 'PROFILE_UPDATED',
  ACCOUNT_VERIFIED = 'ACCOUNT_VERIFIED',
}

@Entity({ name: 'userActivity' })
@Index(['userId', 'createdAt']) // For efficient user activity queries
@Index(['activityType', 'createdAt']) // For activity type filtering
export class UserActivityEntity extends AbstractEntity<UserActivityDto> {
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
    type: 'enum',
    enum: ActivityType,
    nullable: false,
  })
  activityType: ActivityType;

  @Column({
    type: 'text',
    nullable: true,
  })
  description: string;

  @Column({
    type: 'jsonb',
    nullable: true,
  })
  metadata: Record<string, any>;

  @Column({
    nullable: true,
  })
  ipAddress: string;

  @Column({
    type: 'text',
    nullable: true,
  })
  userAgent: string;

  constructor(partial: Partial<UserActivityEntity>) {
    super();
    Object.assign(this, partial);
  }
}
