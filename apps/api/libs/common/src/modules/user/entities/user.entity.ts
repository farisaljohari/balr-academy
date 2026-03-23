import { GenderEnum } from '@app/common/constants/gender.enum';
import { PositionEnum } from '@app/common/constants/position.enum';
import { UserRole } from '@app/common/constants/role.enum';
import { Column, Entity } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { UserDto } from '../dtos';

@Entity({ name: 'user' })
export class UserEntity extends AbstractEntity<UserDto> {
  @Column({
    type: 'uuid',
    default: () => 'gen_random_uuid()',
    nullable: false,
  })
  public uuid: string;

  @Column({ nullable: false, unique: true })
  email: string;

  @Column({ nullable: false })
  public password: string;

  @Column({ nullable: true, name: 'full_name' })
  public fullName: string;

  // NEW: Date of birth (date only)
  @Column({ type: 'date', nullable: true, name: 'date_of_birth' })
  public dateOfBirth?: string; // ISO date (YYYY-MM-DD)

  // NEW: Playing position (enum)
  @Column({
    type: 'enum',
    enum: PositionEnum,
    nullable: true,
    name: 'position',
  })
  public position?: PositionEnum;

  @Column({ nullable: true, name: 'profile_picture' })
  public profilePicture?: string;

  @Column({
    type: 'enum',
    enum: GenderEnum,
    nullable: true,
    name: 'gender',
  })
  public gender?: GenderEnum;

  @Column({ nullable: true, name: 'country' })
  public country?: string; // ISO 3166-1 alpha-2 code (e.g. "SA", "US")

  // NEW: Policy agreement (boolean)
  @Column({
    type: 'boolean',
    nullable: false,
    default: false,
    name: 'policy_agreement',
  })
  public policyAgreement: boolean;

  @Column({ nullable: true, name: 'refresh_token' })
  public refreshToken: string;

  @Column({ nullable: true, default: false, name: 'is_user_verified' })
  public isUserVerified: boolean;

  @Column({ nullable: false, default: true, name: 'is_active' })
  public isActive: boolean;

  // Notification preferences
  @Column({ type: 'boolean', default: true, name: 'notify_training_reminders' })
  public notifyTrainingReminders: boolean;

  @Column({ type: 'boolean', default: true, name: 'notify_event_reminders' })
  public notifyEventReminders: boolean;

  @Column({ type: 'boolean', default: true, name: 'notify_motivation' })
  public notifyMotivation: boolean;

  // Account deletion grace period
  @Column({ type: 'timestamp', nullable: true, name: 'deletion_scheduled_at' })
  public deletionScheduledAt?: Date;

  // User role for access control
  @Column({
    type: 'enum',
    enum: UserRole,
    default: UserRole.USER,
    nullable: false,
  })
  public role: UserRole;

  constructor(partial: Partial<UserEntity>) {
    super();
    Object.assign(this, partial);
  }
}
