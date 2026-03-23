import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SessionPlanEntity } from './entities/session-plan.entity';
import { SessionDrillEntity } from './entities/session-drill.entity';
import { UserSessionProgressEntity } from './entities/user-session-progress.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      SessionPlanEntity,
      SessionDrillEntity,
      UserSessionProgressEntity,
    ]),
  ],
  exports: [TypeOrmModule],
})
export class SessionPlanRepositoryModule {}

