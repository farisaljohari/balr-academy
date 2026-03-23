import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { AppRatingEntity } from '../../libs/common/src/modules/app-rating/entities/app-rating.entity';
import { SubmitRatingDto } from './dtos/submit-rating.dto';

@Injectable()
export class AppRatingService {
  constructor(
    @InjectRepository(AppRatingEntity)
    private readonly ratingRepo: Repository<AppRatingEntity>,
  ) {}

  async submitRating(userId: string, dto: SubmitRatingDto): Promise<AppRatingEntity> {
    // Check if user already rated — update instead of creating duplicate
    const existing = await this.ratingRepo.findOne({ where: { userId } });

    if (existing) {
      existing.rating = dto.rating;
      existing.review = dto.review || existing.review;
      existing.appVersion = dto.appVersion || existing.appVersion;
      existing.platform = dto.platform || existing.platform;
      return this.ratingRepo.save(existing);
    }

    return this.ratingRepo.save(
      new AppRatingEntity({
        userId,
        rating: dto.rating,
        review: dto.review || null,
        appVersion: dto.appVersion || null,
        platform: dto.platform || null,
      }),
    );
  }

  async getUserRating(userId: string): Promise<AppRatingEntity | null> {
    return this.ratingRepo.findOne({ where: { userId } });
  }

  // ─── Admin ───

  async getAllRatings(
    page: number = 1,
    limit: number = 20,
    rating?: number,
  ) {
    const qb = this.ratingRepo
      .createQueryBuilder('r')
      .leftJoin('user', 'u', 'u.uuid = r.user_id::uuid')
      .addSelect('u.full_name', 'userFullName')
      .addSelect('u.email', 'userEmail')
      .orderBy('r.created_at', 'DESC')
      .offset((page - 1) * limit)
      .limit(limit);

    if (rating) {
      qb.andWhere('r.rating = :rating', { rating });
    }

    const raw = await qb.getRawAndEntities();
    const total = await qb.getCount();

    const ratings = raw.entities.map((r, i) => ({
      ...r,
      userFullName: raw.raw[i]?.userFullName || null,
      userEmail: raw.raw[i]?.userEmail || null,
    }));

    return {
      ratings,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getStats() {
    const total = await this.ratingRepo.count();

    const avgResult = await this.ratingRepo
      .createQueryBuilder('r')
      .select('AVG(r.rating)', 'avg')
      .getRawOne();
    const average = avgResult?.avg ? parseFloat(parseFloat(avgResult.avg).toFixed(2)) : 0;

    // Count per star
    const distribution: Record<string, number> = {};
    for (let star = 1; star <= 5; star++) {
      distribution[`${star}`] = await this.ratingRepo.count({ where: { rating: star } });
    }

    // Recent ratings (last 30 days)
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
    const recentCount = await this.ratingRepo
      .createQueryBuilder('r')
      .where('r.created_at > :date', { date: thirtyDaysAgo })
      .getCount();

    return {
      total,
      average,
      distribution,
      recentCount,
    };
  }
}
