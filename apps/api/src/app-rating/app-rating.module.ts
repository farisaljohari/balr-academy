import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppRatingEntity } from '../../libs/common/src/modules/app-rating/entities/app-rating.entity';
import { AppRatingController } from './app-rating.controller';
import { AppRatingService } from './app-rating.service';

@Module({
  imports: [TypeOrmModule.forFeature([AppRatingEntity])],
  controllers: [AppRatingController],
  providers: [AppRatingService],
})
export class AppRatingModule {}
