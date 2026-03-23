import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { AuthenticatedRequest } from '../../libs/common/src/interfaces/authenticated-request.interface';
import { TrainingPlansService } from './training-plans.service';
import { CreateTrainingPlanDto } from '../../libs/common/src/modules/training-plan/dtos/create-training-plan.dto';
import { UpdateTrainingPlanDto } from '../../libs/common/src/modules/training-plan/dtos/update-training-plan.dto';
import { CreatePlanEventDto } from '../../libs/common/src/modules/training-plan/dtos/create-plan-event.dto';

@ApiTags('Training Plans')
@Controller({ version: '1', path: 'training-plans' })
export class TrainingPlansController {
  constructor(private readonly trainingPlansService: TrainingPlansService) {}

  // ─── User endpoints ───

  @Post()
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a new training plan and auto-generate days' })
  async createTrainingPlan(
    @Body() createDto: CreateTrainingPlanDto,
    @Req() req: AuthenticatedRequest,
  ) {
    const plan = await this.trainingPlansService.createTrainingPlan(
      req.user.uuid,
      createDto,
    );
    return {
      statusCode: 201,
      data: plan,
      message: 'Training plan created successfully',
    };
  }

  @Get('active')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: "Get user's active training plan" })
  async getActivePlan(@Req() req: AuthenticatedRequest) {
    const plan = await this.trainingPlansService.getActivePlan(req.user.uuid);
    return {
      statusCode: 200,
      data: plan,
      message: plan
        ? 'Active training plan retrieved successfully'
        : 'No active training plan found',
    };
  }

  @Get('admin')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List all training plans (admin)' })
  async getAllPlansAdmin() {
    const plans = await this.trainingPlansService.getAllPlansAdmin();
    return {
      statusCode: 200,
      data: plans,
      message: 'Training plans retrieved successfully',
    };
  }

  @Get('admin/:id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get training plan detail (admin)' })
  async getPlanDetailAdmin(@Param('id') id: string) {
    const plan = await this.trainingPlansService.getPlanDetailAdmin(id);
    return {
      statusCode: 200,
      data: plan,
      message: 'Training plan detail retrieved successfully',
    };
  }

  @Get('last-completed')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get the most recently completed training plan' })
  async getLastCompletedPlan(@Req() req: AuthenticatedRequest) {
    const plan = await this.trainingPlansService.getLastCompletedPlan(
      req.user.uuid,
    );
    return {
      statusCode: 200,
      data: plan,
      message: plan
        ? 'Last completed plan retrieved'
        : 'No completed plan found',
    };
  }

  @Patch(':id/finalize')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Finalize an active plan (mark as completed)' })
  async finalizePlan(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    const plan = await this.trainingPlansService.finalizePlan(
      id,
      req.user.uuid,
    );
    return {
      statusCode: 200,
      data: plan,
      message: 'Training plan finalized successfully',
    };
  }

  @Get(':id/summary')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get aggregated summary for a training plan' })
  async getPlanSummary(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    const summary = await this.trainingPlansService.getPlanSummary(
      id,
      req.user.uuid,
    );
    return {
      statusCode: 200,
      data: summary,
      message: 'Plan summary retrieved successfully',
    };
  }

  @Patch(':id/cancel')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Cancel an active training plan (soft delete)' })
  async cancelTrainingPlan(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    await this.trainingPlansService.cancelTrainingPlan(id, req.user.uuid);
    return {
      statusCode: 200,
      message: 'Training plan cancelled successfully',
    };
  }

  @Patch(':id/dismiss')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Dismiss a completed training plan' })
  async dismissCompletedPlan(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    await this.trainingPlansService.dismissCompletedPlan(id, req.user.uuid);
    return {
      statusCode: 200,
      message: 'Completed plan dismissed successfully',
    };
  }

  @Patch(':id/edit')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Edit an active training plan (schedule only)' })
  async editTrainingPlan(
    @Param('id') id: string,
    @Body() updateDto: UpdateTrainingPlanDto,
    @Req() req: AuthenticatedRequest,
  ) {
    const plan = await this.trainingPlansService.editTrainingPlan(
      id,
      req.user.uuid,
      updateDto,
    );
    return {
      statusCode: 200,
      data: plan,
      message: 'Training plan updated successfully',
    };
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get training plan by ID' })
  async getTrainingPlanById(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    const plan = await this.trainingPlansService.getTrainingPlanById(
      id,
      req.user.uuid,
    );
    return {
      statusCode: 200,
      data: plan,
      message: 'Training plan retrieved successfully',
    };
  }

  @Get(':id/calendar')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get calendar data for a specific month' })
  async getCalendarMonth(
    @Param('id') id: string,
    @Query('month') month: string,
    @Req() req: AuthenticatedRequest,
  ) {
    const data = await this.trainingPlansService.getCalendarMonth(
      id,
      req.user.uuid,
      month,
    );
    return {
      statusCode: 200,
      data,
      message: 'Calendar data retrieved successfully',
    };
  }

  @Patch(':id/days/:dayId/complete')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark a training day as completed' })
  async markDayComplete(
    @Param('id') planId: string,
    @Param('dayId') dayId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    const day = await this.trainingPlansService.markDayComplete(
      planId,
      dayId,
      req.user.uuid,
    );
    return {
      statusCode: 200,
      data: day,
      message: 'Training day marked as completed',
    };
  }

  @Post(':id/days/:dayId/drill-progress')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update plan day drill completion progress' })
  async updatePlanDayDrillProgress(
    @Param('id') planId: string,
    @Param('dayId') dayId: string,
    @Body() body: { drillId: string },
  ) {
    const day = await this.trainingPlansService.updatePlanDayDrillProgress(
      planId,
      dayId,
      body.drillId,
    );
    return {
      statusCode: 200,
      data: day,
      message: 'Plan day drill progress updated',
    };
  }

  @Patch(':id/days/:dayId/session')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Swap session on a training day' })
  async swapDaySession(
    @Param('id') planId: string,
    @Param('dayId') dayId: string,
    @Body() body: { sessionId: string },
  ) {
    const day = await this.trainingPlansService.swapDaySession(
      planId,
      dayId,
      body.sessionId,
    );
    return {
      statusCode: 200,
      data: day,
      message: 'Session swapped successfully',
    };
  }

  @Delete(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete a training plan' })
  async deleteTrainingPlan(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    await this.trainingPlansService.deleteTrainingPlan(id, req.user.uuid);
    return {
      statusCode: 200,
      message: 'Training plan deleted successfully',
    };
  }

  // ─── Events ───

  @Post('events')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add a custom event to the calendar' })
  async addEvent(@Body() createDto: CreatePlanEventDto, @Req() req: AuthenticatedRequest) {
    const event = await this.trainingPlansService.addEvent(
      req.user.uuid,
      createDto,
    );
    return {
      statusCode: 201,
      data: event,
      message: 'Event added successfully',
    };
  }

  @Delete('events/:eventId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete a custom event' })
  async deleteEvent(@Param('eventId') eventId: string, @Req() req: AuthenticatedRequest) {
    await this.trainingPlansService.deleteEvent(eventId, req.user.uuid);
    return {
      statusCode: 200,
      message: 'Event deleted successfully',
    };
  }
}
