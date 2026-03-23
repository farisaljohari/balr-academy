import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { TrainingPlansController } from './training-plans.controller';
import { TrainingPlansService } from './training-plans.service';
import { TrainingPlanRepositoryModule } from '../../libs/common/src/modules/training-plan/training-plan.repository.module';
import { SessionPlanEntity } from '../../libs/common/src/modules/session-plan/entities/session-plan.entity';
import { SessionDrillEntity } from '../../libs/common/src/modules/session-plan/entities/session-drill.entity';
import { DrillSessionEntity } from '../../libs/common/src/modules/drill-session/entities/drill-session.entity';
import { UserProgressEntity } from '../../libs/common/src/modules/user-progress/entities/user-progress.entity';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [
    TrainingPlanRepositoryModule,
    TypeOrmModule.forFeature([
      SessionPlanEntity,
      SessionDrillEntity,
      DrillSessionEntity,
      UserProgressEntity,
      UserEntity,
    ]),
    NotificationsModule,
  ],
  controllers: [TrainingPlansController],
  providers: [TrainingPlansService],
  exports: [TrainingPlansService],
})
export class TrainingPlansModule {}
