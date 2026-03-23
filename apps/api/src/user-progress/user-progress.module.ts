import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { UserProgressController } from './user-progress.controller';
import { UserProgressService } from './user-progress.service';
import { UserProgressEntity } from '@app/common/modules/user-progress/entities/user-progress.entity';
import { DrillSessionEntity } from '@app/common/modules/drill-session/entities/drill-session.entity';
import { UserSessionProgressEntity } from '@app/common/modules/session-plan/entities/user-session-progress.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([UserProgressEntity, DrillSessionEntity, UserSessionProgressEntity]),
  ],
  controllers: [UserProgressController],
  providers: [UserProgressService],
  exports: [UserProgressService],
})
export class UserProgressModule {}
