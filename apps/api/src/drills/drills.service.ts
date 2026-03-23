import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { DrillCategoryEntity } from '../../libs/common/src/modules/drill-category/entities/drill-category.entity';
import { DrillEntity } from '../../libs/common/src/modules/drill/entities/drill.entity';
import { CreateDrillDto } from './dtos/create-drill.dto';
import { UpdateDrillDto } from './dtos/update-drill.dto';
import { S3Service } from '../s3/s3.service';

@Injectable()
export class DrillsService {
  constructor(
    @InjectRepository(DrillCategoryEntity)
    private readonly categoryRepository: Repository<DrillCategoryEntity>,
    @InjectRepository(DrillEntity)
    private readonly drillRepository: Repository<DrillEntity>,
    private readonly s3Service: S3Service,
  ) {}

  async getAllCategories(): Promise<DrillCategoryEntity[]> {
    return await this.categoryRepository.find({
      order: { createdAt: 'ASC' },
    });
  }

  async getDrillsByCategory(categoryId: string): Promise<DrillEntity[]> {
    return await this.drillRepository.find({
      where: { categoryId },
      order: { sortOrder: 'DESC', createdAt: 'DESC' },
    });
  }

  async createCategory(data: { title: string; image: string }): Promise<DrillCategoryEntity> {
    const category = this.categoryRepository.create(data);
    return await this.categoryRepository.save(category);
  }

  async updateCategory(id: string, data: { title?: string; image?: string }): Promise<DrillCategoryEntity> {
    const category = await this.categoryRepository.findOne({ where: { uuid: id } });
    if (!category) {
      throw new NotFoundException('Category not found');
    }
    Object.assign(category, data);
    return await this.categoryRepository.save(category);
  }

  async deleteCategory(id: string): Promise<void> {
    const category = await this.categoryRepository.findOne({ where: { uuid: id } });
    if (!category) {
      throw new NotFoundException('Category not found');
    }

    // Get all drills in this category and delete their videos from S3
    const drills = await this.drillRepository.find({ where: { categoryId: id } });
    for (const drill of drills) {
      if (drill.videoUrl) {
        await this.s3Service.deleteFile(drill.videoUrl);
      }
    }

    // Delete all drills in this category
    await this.drillRepository.delete({ categoryId: id });
    await this.categoryRepository.delete({ uuid: id });
  }

  async createDrill(data: CreateDrillDto): Promise<DrillEntity> {
    // Auto-convert distance from feet to meters (1 ft = 0.3 m)
    if (data.distanceFeet != null) {
      data.distanceMeters = data.distanceFeet * 0.3;
    }

    // Get the maximum sortOrder for the category and set new drill to max + 1
    const maxSortOrder = await this.drillRepository
      .createQueryBuilder('drill')
      .select('MAX(drill.sortOrder)', 'max')
      .where('drill.categoryId = :categoryId', { categoryId: data.categoryId })
      .getRawOne();

    const newSortOrder = (maxSortOrder?.max || 0) + 1;

    const drill = this.drillRepository.create({
      ...data,
      sortOrder: newSortOrder,
    });
    const savedDrill = await this.drillRepository.save(drill);
    return Array.isArray(savedDrill) ? savedDrill[0] : savedDrill;
  }

  async updateDrill(id: string, data: UpdateDrillDto): Promise<DrillEntity> {
    const drill = await this.drillRepository.findOne({ where: { uuid: id } });
    if (!drill) {
      throw new NotFoundException('Drill not found');
    }

    // Auto-convert distance from feet to meters (1 ft = 0.3 m)
    if (data.distanceFeet != null) {
      data.distanceMeters = data.distanceFeet * 0.3;
    }

    // If updating with a new video URL, delete the old video from S3
    if (data.videoUrl && drill.videoUrl && data.videoUrl !== drill.videoUrl) {
      await this.s3Service.deleteFile(drill.videoUrl);
    }

    Object.assign(drill, data);
    return await this.drillRepository.save(drill);
  }

  async deleteDrill(id: string): Promise<void> {
    const drill = await this.drillRepository.findOne({ where: { uuid: id } });
    if (!drill) {
      throw new NotFoundException('Drill not found');
    }

    // Delete video from S3 if it exists
    if (drill.videoUrl) {
      await this.s3Service.deleteFile(drill.videoUrl);
    }

    await this.drillRepository.delete({ uuid: id });
  }

  async updateDrillsOrder(drills: Array<{ id: string; sortOrder: number }>): Promise<void> {
    // Update each drill's sortOrder
    for (const drillData of drills) {
      await this.drillRepository.update(
        { uuid: drillData.id },
        { sortOrder: drillData.sortOrder },
      );
    }
  }
}
