import { Column, Entity, Index } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { UserSessionProgressDto } from '../dtos/user-session-progress.dto';

@Entity({ name: 'user_session_progress' })
@Index(['userId', 'sessionId'])
export class UserSessionProgressEntity extends AbstractEntity<UserSessionProgressDto> {
  @Column({ nullable: false, name: 'user_id' })
  public userId: string;

  @Column({ nullable: false, name: 'session_id' })
  public sessionId: string;

  @Column({ type: 'simple-array', nullable: false, default: '', name: 'completed_drill_ids' })
  public completedDrillIds: string[]; // Array of drill UUIDs completed in this session

  @Column({ type: 'timestamp', nullable: true, name: 'last_accessed_at' })
  public lastAccessedAt: Date;

  constructor(partial: Partial<UserSessionProgressEntity>) {
    super();
    Object.assign(this, partial);
  }
}

