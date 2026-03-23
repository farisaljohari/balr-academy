import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule } from '@nestjs/config';
import { SeederService } from './seeder.service';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { ImprovesEntity } from '../../libs/common/src/modules/improves/entities/improves.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([UserEntity, ImprovesEntity]),
    ConfigModule,
  ],
  providers: [SeederService],
  exports: [SeederService],
})
export class SeederModule {}
