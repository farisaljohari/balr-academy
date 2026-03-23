import { Injectable, NotFoundException, ConflictException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ImprovesEntity } from '../../libs/common/src/modules/improves/entities/improves.entity';

@Injectable()
export class ImprovesService {
  constructor(
    @InjectRepository(ImprovesEntity)
    private readonly improvesRepository: Repository<ImprovesEntity>,
  ) {}

  async getAll(): Promise<ImprovesEntity[]> {
    return await this.improvesRepository.find({
      order: { name: 'ASC' },
    });
  }

  async getById(id: string): Promise<ImprovesEntity> {
    const improve = await this.improvesRepository.findOne({ where: { uuid: id } });
    if (!improve) {
      throw new NotFoundException('Improve not found');
    }
    return improve;
  }

  async create(data: { name: string; icon?: string }): Promise<ImprovesEntity> {
    // Check if improve with same name already exists
    const existing = await this.improvesRepository.findOne({ where: { name: data.name } });
    if (existing) {
      throw new ConflictException('An improve with this name already exists');
    }

    const improve = this.improvesRepository.create(data);
    return await this.improvesRepository.save(improve);
  }

  async update(id: string, data: { name?: string; icon?: string }): Promise<ImprovesEntity> {
    const improve = await this.improvesRepository.findOne({ where: { uuid: id } });
    if (!improve) {
      throw new NotFoundException('Improve not found');
    }

    // Check if updating to a name that already exists (for another record)
    if (data.name && data.name !== improve.name) {
      const existing = await this.improvesRepository.findOne({ where: { name: data.name } });
      if (existing) {
        throw new ConflictException('An improve with this name already exists');
      }
    }

    Object.assign(improve, data);
    return await this.improvesRepository.save(improve);
  }

  async delete(id: string): Promise<void> {
    const improve = await this.improvesRepository.findOne({ where: { uuid: id } });
    if (!improve) {
      throw new NotFoundException('Improve not found');
    }
    await this.improvesRepository.delete({ uuid: id });
  }
}
