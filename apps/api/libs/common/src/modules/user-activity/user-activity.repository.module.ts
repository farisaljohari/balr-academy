import { Global, Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { UserActivityEntity } from './entities/user-activity.entity';
import { UserActivityRepository } from './repositories/user-activity.repository';

@Global()
@Module({
  imports: [TypeOrmModule.forFeature([UserActivityEntity])],
  providers: [UserActivityRepository],
  exports: [UserActivityRepository],
})
export class UserActivityRepositoryModule {}
