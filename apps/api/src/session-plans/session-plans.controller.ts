import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { AuthenticatedRequest } from '../../libs/common/src/interfaces/authenticated-request.interface';
import { SessionPlansService } from './session-plans.service';
import { CreateSessionPlanDto } from '../../libs/common/src/modules/session-plan/dtos/create-session-plan.dto';
import { UpdateSessionPlanDto } from '../../libs/common/src/modules/session-plan/dtos/update-session-plan.dto';

@ApiTags('Session Plans')
@Controller({ version: '1', path: 'session-plans' })
export class SessionPlansController {
  constructor(private readonly sessionPlansService: SessionPlansService) {}

  // Admin-only endpoints
  @Post()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a new session plan' })
  async createSessionPlan(@Body() createDto: CreateSessionPlanDto) {
    const sessionPlan = await this.sessionPlansService.createSessionPlan(createDto);
    return {
      statusCode: 201,
      data: sessionPlan,
      message: 'Session plan created successfully',
    };
  }

  @Get()
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get all session plans' })
  async getAllSessionPlans(@Req() req: AuthenticatedRequest) {
    const sessionPlans = await this.sessionPlansService.getAllSessionPlans();
    
    // If user (not admin), include their progress
    if (req.user.role !== UserRole.SUPER_ADMIN) {
      const plansWithProgress = await Promise.all(
        sessionPlans.map(async (plan) => {
          const progress = await this.sessionPlansService.getUserSessionProgress(
            req.user.uuid,
            plan.uuid,
          );
          return {
            ...plan,
            userProgress: progress,
          };
        }),
      );
      return {
        statusCode: 200,
        data: plansWithProgress,
        message: 'Session plans retrieved successfully',
      };
    }

    return {
      statusCode: 200,
      data: sessionPlans,
      message: 'Session plans retrieved successfully',
    };
  }

  @Get('drills/usage')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get all drills with session usage information' })
  async getDrillsWithSessionUsage() {
    const drills = await this.sessionPlansService.getDrillsWithSessionUsage();
    return {
      statusCode: 200,
      data: drills,
      message: 'Drills with session usage retrieved successfully',
    };
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get session plan by ID' })
  async getSessionPlanById(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    const sessionPlan = await this.sessionPlansService.getSessionPlanById(id);
    
    // If user (not admin), include their progress
    if (req.user.role !== UserRole.SUPER_ADMIN) {
      const progress = await this.sessionPlansService.getUserSessionProgress(
        req.user.uuid,
        id,
      );
      return {
        statusCode: 200,
        data: {
          ...sessionPlan,
          userProgress: progress,
        },
        message: 'Session plan retrieved successfully',
      };
    }

    return {
      statusCode: 200,
      data: sessionPlan,
      message: 'Session plan retrieved successfully',
    };
  }

  @Patch(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update session plan' })
  async updateSessionPlan(
    @Param('id') id: string,
    @Body() updateDto: UpdateSessionPlanDto,
  ) {
    const sessionPlan = await this.sessionPlansService.updateSessionPlan(id, updateDto);
    return {
      statusCode: 200,
      data: sessionPlan,
      message: 'Session plan updated successfully',
    };
  }

  @Delete(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete session plan' })
  async deleteSessionPlan(@Param('id') id: string) {
    await this.sessionPlansService.deleteSessionPlan(id);
    return {
      statusCode: 200,
      message: 'Session plan deleted successfully',
    };
  }

  // User endpoints
  @Post(':id/progress')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update user progress for a session (mark drill as completed)' })
  async updateUserSessionProgress(
    @Param('id') sessionId: string,
    @Body() body: { drillId: string },
    @Req() req: AuthenticatedRequest,
  ) {
    const progress = await this.sessionPlansService.updateUserSessionProgress(
      req.user.uuid,
      sessionId,
      body.drillId,
    );
    return {
      statusCode: 200,
      data: progress,
      message: 'Session progress updated successfully',
    };
  }
}

