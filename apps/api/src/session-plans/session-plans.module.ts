import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SessionPlansController } from './session-plans.controller';
import { SessionPlansService } from './session-plans.service';
import { SessionPlanRepositoryModule } from '../../libs/common/src/modules/session-plan/session-plan.repository.module';
import { DrillEntity } from '../../libs/common/src/modules/drill/entities/drill.entity';

@Module({
  imports: [
    SessionPlanRepositoryModule,
    TypeOrmModule.forFeature([DrillEntity]),
  ],
  controllers: [SessionPlansController],
  providers: [SessionPlansService],
  exports: [SessionPlansService],
})
export class SessionPlansModule {}

