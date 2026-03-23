import {
  Body,
  Controller,
  Get,
  HttpStatus,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '@app/common/guards/jwt.auth.guard';
import { RolesGuard } from '@app/common/guards/roles.guard';
import { Roles } from '@app/common/decorators/roles.decorator';
import { UserRole } from '@app/common/constants/role.enum';
import { AuthenticatedRequest } from '@app/common/interfaces/authenticated-request.interface';
import { AppRatingService } from './app-rating.service';
import { SubmitRatingDto } from './dtos/submit-rating.dto';

@ApiTags('App Rating')
@Controller()
export class AppRatingController {
  constructor(private readonly ratingService: AppRatingService) {}

  // ─── User Endpoints ───

  @Post('app/rate')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Submit or update app rating' })
  async submitRating(@Req() req: AuthenticatedRequest, @Body() dto: SubmitRatingDto) {
    const rating = await this.ratingService.submitRating(req.user.uuid, dto);
    return {
      statusCode: HttpStatus.OK,
      data: rating,
      message: 'Rating submitted successfully',
    };
  }

  @Get('app/rate')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user rating' })
  async getUserRating(@Req() req: AuthenticatedRequest) {
    const rating = await this.ratingService.getUserRating(req.user.uuid);
    return {
      statusCode: HttpStatus.OK,
      data: rating,
      message: rating ? 'Rating retrieved' : 'No rating yet',
    };
  }

  // ─── Admin Endpoints ───

  @Get('admin/ratings')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get all ratings (admin)' })
  async getAllRatings(
    @Query('page') page: string = '1',
    @Query('limit') limit: string = '20',
    @Query('rating') rating?: string,
  ) {
    const result = await this.ratingService.getAllRatings(
      parseInt(page, 10) || 1,
      parseInt(limit, 10) || 20,
      rating ? parseInt(rating, 10) : undefined,
    );
    return {
      statusCode: HttpStatus.OK,
      ...result,
    };
  }

  @Get('admin/ratings/stats')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get rating statistics (admin)' })
  async getRatingStats() {
    const stats = await this.ratingService.getStats();
    return {
      statusCode: HttpStatus.OK,
      data: stats,
      message: 'Rating statistics retrieved',
    };
  }
}
