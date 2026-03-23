import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { DrillsController } from './drills.controller';
import { DrillsService } from './drills.service';
import { DrillCategoryEntity } from '../../libs/common/src/modules/drill-category/entities/drill-category.entity';
import { DrillEntity } from '../../libs/common/src/modules/drill/entities/drill.entity';
import { S3Module } from '../s3/s3.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([DrillCategoryEntity, DrillEntity]),
    S3Module,
  ],
  controllers: [DrillsController],
  providers: [DrillsService],
  exports: [DrillsService],
})
export class DrillsModule {}
