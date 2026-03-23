import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { DrillEntity } from '../../libs/common/src/modules/drill/entities/drill.entity';
import { CreateSessionPlanDto } from '../../libs/common/src/modules/session-plan/dtos/create-session-plan.dto';
import { UpdateSessionPlanDto } from '../../libs/common/src/modules/session-plan/dtos/update-session-plan.dto';
import { SessionDrillEntity } from '../../libs/common/src/modules/session-plan/entities/session-drill.entity';
import { SessionPlanEntity } from '../../libs/common/src/modules/session-plan/entities/session-plan.entity';
import { UserSessionProgressEntity } from '../../libs/common/src/modules/session-plan/entities/user-session-progress.entity';

@Injectable()
export class SessionPlansService {
  constructor(
    @InjectRepository(SessionPlanEntity)
    private readonly sessionPlanRepository: Repository<SessionPlanEntity>,
    @InjectRepository(SessionDrillEntity)
    private readonly sessionDrillRepository: Repository<SessionDrillEntity>,
    @InjectRepository(UserSessionProgressEntity)
    private readonly userSessionProgressRepository: Repository<UserSessionProgressEntity>,
    @InjectRepository(DrillEntity)
    private readonly drillRepository: Repository<DrillEntity>,
  ) {}

  async createSessionPlan(
    createDto: CreateSessionPlanDto,
  ): Promise<SessionPlanEntity> {
    // Create session plan
    const sessionPlan = this.sessionPlanRepository.create({
      name: createDto.name,
      image: createDto.image,
      level: createDto.level || 'Beginner',
    });
    const savedSessionPlan = await this.sessionPlanRepository.save(sessionPlan);

    // Create session drills
    if (createDto.drills && createDto.drills.length > 0) {
      const sessionDrills = createDto.drills.map((drill) =>
        this.sessionDrillRepository.create({
          sessionId: savedSessionPlan.uuid,
          drillId: drill.drillId,
          order: drill.order,
        }),
      );
      await this.sessionDrillRepository.save(sessionDrills);
    }

    return this.getSessionPlanById(savedSessionPlan.uuid);
  }

  async getAllSessionPlans(): Promise<SessionPlanEntity[]> {
    const sessionPlans = await this.sessionPlanRepository.find({
      order: { createdAt: 'DESC' },
    });

    // Load drills for each session plan with category information
    return Promise.all(
      sessionPlans.map(async (plan) => {
        const drills = await this.sessionDrillRepository.find({
          where: { sessionId: plan.uuid },
          relations: ['drill', 'drill.category'],
          order: { order: 'ASC' },
        });

        // Map drills to include category title
        const drillsWithCategory = drills.map((sessionDrill) => ({
          ...sessionDrill,
          drill: sessionDrill.drill
            ? {
                ...sessionDrill.drill,
                categoryTitle: sessionDrill.drill.category?.title || null,
              }
            : null,
        }));

        return {
          ...plan,
          drills: drillsWithCategory,
        } as any;
      }),
    );
  }

  async getSessionPlanById(id: string): Promise<SessionPlanEntity> {
    const sessionPlan = await this.sessionPlanRepository.findOne({
      where: { uuid: id },
    });

    if (!sessionPlan) {
      throw new NotFoundException(`Session plan with ID ${id} not found`);
    }

    // Load drills with category information
    const drills = await this.sessionDrillRepository.find({
      where: { sessionId: id },
      relations: ['drill', 'drill.category'],
      order: { order: 'ASC' },
    });

    // Map drills to include category title
    const drillsWithCategory = drills.map((sessionDrill) => ({
      ...sessionDrill,
      drill: sessionDrill.drill
        ? {
            ...sessionDrill.drill,
            categoryTitle: sessionDrill.drill.category?.title || null,
          }
        : null,
    }));

    return {
      ...sessionPlan,
      drills: drillsWithCategory,
    } as any;
  }

  async updateSessionPlan(
    id: string,
    updateDto: UpdateSessionPlanDto,
  ): Promise<SessionPlanEntity> {
    const sessionPlan = await this.sessionPlanRepository.findOne({
      where: { uuid: id },
    });

    if (!sessionPlan) {
      throw new NotFoundException(`Session plan with ID ${id} not found`);
    }

    // Update session plan fields
    if (updateDto.name !== undefined) {
      sessionPlan.name = updateDto.name;
    }
    if (updateDto.image !== undefined) {
      sessionPlan.image = updateDto.image;
    }
    if (updateDto.level !== undefined) {
      sessionPlan.level = updateDto.level;
    }
    await this.sessionPlanRepository.save(sessionPlan);

    // Update drills if provided
    if (updateDto.drills !== undefined) {
      // Delete existing drills
      await this.sessionDrillRepository.delete({ sessionId: id });

      // Create new drills
      if (updateDto.drills.length > 0) {
        const sessionDrills = updateDto.drills.map((drill) =>
          this.sessionDrillRepository.create({
            sessionId: id,
            drillId: drill.drillId,
            order: drill.order,
          }),
        );
        await this.sessionDrillRepository.save(sessionDrills);
      }
    }

    return this.getSessionPlanById(id);
  }

  async deleteSessionPlan(id: string): Promise<void> {
    const sessionPlan = await this.sessionPlanRepository.findOne({
      where: { uuid: id },
    });

    if (!sessionPlan) {
      throw new NotFoundException(`Session plan with ID ${id} not found`);
    }

    // Delete session drills
    await this.sessionDrillRepository.delete({ sessionId: id });

    // Delete session plan
    await this.sessionPlanRepository.remove(sessionPlan);
  }

  async getDrillsWithSessionUsage(): Promise<any[]> {
    const allDrills = await this.drillRepository.find({
      relations: ['category'],
      order: { createdAt: 'DESC' },
    });

    // Get all session drills to find usage
    const allSessionDrills = await this.sessionDrillRepository.find({
      relations: ['session'],
    });

    // Group session drills by drillId
    const drillUsageMap = new Map<
      string,
      Array<{ uuid: string; name: string }>
    >();
    allSessionDrills.forEach((sessionDrill) => {
      if (!drillUsageMap.has(sessionDrill.drillId)) {
        drillUsageMap.set(sessionDrill.drillId, []);
      }
      drillUsageMap.get(sessionDrill.drillId)!.push({
        uuid: sessionDrill.session.uuid,
        name: sessionDrill.session.name,
      });
    });

    // Map drills with usage info and category
    return allDrills.map((drill) => ({
      ...drill,
      usedInSessions: drillUsageMap.get(drill.uuid) || [],
      categoryTitle: drill.category?.title || null,
    }));
  }

  async getUserSessionProgress(
    userId: string,
    sessionId: string,
  ): Promise<UserSessionProgressEntity | null> {
    const progress = await this.userSessionProgressRepository.findOne({
      where: { userId, sessionId },
    });

    if (!progress) {
      // Return default progress if not found
      return {
        uuid: '',
        userId,
        sessionId,
        completedDrillIds: [],
        lastAccessedAt: new Date(),
        createdAt: new Date(),
        updatedAt: new Date(),
      } as UserSessionProgressEntity;
    }

    return progress;
  }

  async updateUserSessionProgress(
    userId: string,
    sessionId: string,
    drillId: string,
  ): Promise<UserSessionProgressEntity> {
    // Get or create session progress
    let sessionProgress = await this.userSessionProgressRepository.findOne({
      where: { userId, sessionId },
    });

    if (!sessionProgress) {
      sessionProgress = this.userSessionProgressRepository.create({
        userId,
        sessionId,
        completedDrillIds: [],
        lastAccessedAt: new Date(),
      });
    }

    // Add drill to completed drills if not already present
    const completedDrillIds = sessionProgress.completedDrillIds || [];
    if (!completedDrillIds.includes(drillId)) {
      completedDrillIds.push(drillId);
      sessionProgress.completedDrillIds = completedDrillIds;
    }

    sessionProgress.lastAccessedAt = new Date();
    return await this.userSessionProgressRepository.save(sessionProgress);
  }
}
