import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ImprovesController } from './improves.controller';
import { ImprovesService } from './improves.service';
import { ImprovesEntity } from '../../libs/common/src/modules/improves/entities/improves.entity';

@Module({
  imports: [TypeOrmModule.forFeature([ImprovesEntity])],
  controllers: [ImprovesController],
  providers: [ImprovesService],
  exports: [ImprovesService, TypeOrmModule],
})
export class ImprovesModule {}
