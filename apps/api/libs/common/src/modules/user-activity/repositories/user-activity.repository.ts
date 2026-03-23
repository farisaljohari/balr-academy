import { Injectable } from '@nestjs/common';
import { DataSource, Repository } from 'typeorm';
import { UserActivityEntity } from '../entities/user-activity.entity';

@Injectable()
export class UserActivityRepository extends Repository<UserActivityEntity> {
  constructor(private dataSource: DataSource) {
    super(UserActivityEntity, dataSource.createEntityManager());
  }
}
