import { Controller, Get, Post, Body, Param, UseGuards, Req, ForbiddenException } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { UserProgressService } from './user-progress.service';
import { JwtAuthGuard } from '@app/common/guards/jwt.auth.guard';
import { RolesGuard } from '@app/common/guards/roles.guard';
import { Roles } from '@app/common/decorators/roles.decorator';
import { UserRole } from '@app/common/constants/role.enum';
import { AuthenticatedRequest } from '@app/common/interfaces/authenticated-request.interface';
import { CompleteDrillSessionDto } from '@app/common/modules/drill-session/dtos/drill-session.dto';

@ApiTags('user-progress')
@Controller('user-progress')
export class UserProgressController {
  constructor(private readonly userProgressService: UserProgressService) {}

  @Get('/')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user progress' })
  async getUserProgress(@Req() req: AuthenticatedRequest) {
    const progress = await this.userProgressService.getUserProgress(req.user.uuid);

    // Calculate additional fields
    const pointsInCurrentLevel = progress.totalPoints % 2000;
    const pointsToNextLevel = 2000 - pointsInCurrentLevel;
    const levelProgress = (pointsInCurrentLevel / 2000) * 100;
    const successRate =
      progress.totalRepsCompleted > 0
        ? (progress.totalCorrectReps / progress.totalRepsCompleted) * 100
        : 0;

    return {
      statusCode: 200,
      data: {
        ...progress,
        pointsToNextLevel,
        levelProgress,
        successRate,
      },
      message: 'User progress retrieved successfully',
    };
  }

  @Get('/:userId')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get specific user progress (admin only)' })
  async getSpecificUserProgress(@Param('userId') userId: string) {
    const progress = await this.userProgressService.getUserProgress(userId);

    // Calculate additional fields
    const pointsInCurrentLevel = progress.totalPoints % 2000;
    const pointsToNextLevel = 2000 - pointsInCurrentLevel;
    const levelProgress = (pointsInCurrentLevel / 2000) * 100;
    const successRate =
      progress.totalRepsCompleted > 0
        ? (progress.totalCorrectReps / progress.totalRepsCompleted) * 100
        : 0;

    return {
      statusCode: 200,
      data: {
        ...progress,
        pointsToNextLevel,
        levelProgress,
        successRate,
      },
      message: 'User progress retrieved successfully',
    };
  }

  @Post('/complete-session')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Complete a drill session and update progress' })
  async completeDrillSession(
    @Req() req: AuthenticatedRequest,
    @Body() sessionData: CompleteDrillSessionDto,
  ) {
    const result = await this.userProgressService.completeDrillSession(
      req.user.uuid,
      sessionData,
    );

    return {
      statusCode: 201,
      data: result,
      message: 'Drill session completed successfully',
    };
  }

  @Get('/history/:limit?')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get user drill history' })
  async getDrillHistory(
    @Req() req: AuthenticatedRequest,
    @Param('limit') limit?: number,
  ) {
    const history = await this.userProgressService.getDrillHistory(
      req.user.uuid,
      limit || 10,
    );

    return {
      statusCode: 200,
      data: history,
      message: 'Drill history retrieved successfully',
    };
  }
}
