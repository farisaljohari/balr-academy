import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { TrainingPlanEntity } from './entities/training-plan.entity';
import { TrainingPlanDayEntity } from './entities/training-plan-day.entity';
import { PlanEventEntity } from './entities/plan-event.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      TrainingPlanEntity,
      TrainingPlanDayEntity,
      PlanEventEntity,
    ]),
  ],
  exports: [TypeOrmModule],
})
export class TrainingPlanRepositoryModule {}
