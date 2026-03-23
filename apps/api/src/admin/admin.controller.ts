import {
  Controller,
  Get,
  UseGuards,
  Param,
  Patch,
  Delete,
  Body,
  Query,
  Post,
  HttpStatus,
  Header,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { AdminService } from './admin.service';
import { UserQueryDto } from './dtos/user-query.dto';
import { AdminUserUpdateDto } from './dtos/user-update.dto';

@ApiTags('Admin')
@ApiBearerAuth()
@Controller({ version: '1', path: 'admin' })
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.SUPER_ADMIN)
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Get('users')
  @ApiOperation({ summary: 'Get all users with pagination, search, and filters' })
  async getAllUsers(@Query() query: UserQueryDto) {
    const result = await this.adminService.getUsersWithPagination(query);
    return {
      statusCode: HttpStatus.OK,
      data: result.users,
      pagination: result.pagination,
      message: 'Users retrieved successfully',
    };
  }

  @Get('users/:id/detail')
  @ApiOperation({ summary: 'Get user detail with statistics' })
  async getUserDetail(@Param('id') id: string) {
    const user = await this.adminService.getUserDetail(id);
    return {
      statusCode: HttpStatus.OK,
      data: user,
      message: 'User detail retrieved successfully',
    };
  }

  @Get('users/:id')
  @ApiOperation({ summary: 'Get user by ID (simple)' })
  async getUserById(@Param('id') id: string) {
    const user = await this.adminService.getUserDetail(id);
    return {
      statusCode: HttpStatus.OK,
      data: user,
      message: 'User retrieved successfully',
    };
  }

  @Patch('users/:id')
  @ApiOperation({ summary: 'Update user information' })
  async updateUser(
    @Param('id') id: string,
    @Body() updateDto: AdminUserUpdateDto,
  ) {
    const user = await this.adminService.updateUser(id, updateDto);
    return {
      statusCode: HttpStatus.OK,
      data: user,
      message: 'User updated successfully',
    };
  }

  @Delete('users/:id')
  @ApiOperation({ summary: 'Deactivate user (soft delete)' })
  async deleteUser(@Param('id') id: string) {
    await this.adminService.updateUser(id, { isActive: false });
    return {
      statusCode: HttpStatus.OK,
      message: 'User deactivated successfully',
    };
  }

  // Session Management Endpoints
  @Get('users/:id/sessions')
  @ApiOperation({ summary: 'Get all sessions for a user' })
  async getUserSessions(@Param('id') id: string) {
    const sessions = await this.adminService.getUserSessions(id);
    return {
      statusCode: HttpStatus.OK,
      data: sessions,
      message: 'User sessions retrieved successfully',
    };
  }

  @Delete('users/:id/sessions/:sessionId')
  @ApiOperation({ summary: 'Force logout a specific user session' })
  async logoutUserSession(
    @Param('id') userId: string,
    @Param('sessionId') sessionId: string,
  ) {
    const result = await this.adminService.logoutUserSession(userId, sessionId);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Session logged out successfully',
    };
  }

  @Post('users/:id/logout-all')
  @ApiOperation({ summary: 'Force logout all user sessions' })
  async logoutAllUserSessions(@Param('id') userId: string) {
    const result = await this.adminService.logoutAllUserSessions(userId);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'All sessions logged out successfully',
    };
  }

  // Activity Endpoints
  @Get('users/:id/activity')
  @ApiOperation({ summary: 'Get user activity history' })
  @ApiQuery({ name: 'limit', required: false, type: Number, description: 'Number of activities to return' })
  async getUserActivity(
    @Param('id') userId: string,
    @Query('limit') limit?: number,
  ) {
    const activities = await this.adminService.getUserActivity(userId, limit);
    return {
      statusCode: HttpStatus.OK,
      data: activities,
      message: 'User activity retrieved successfully',
    };
  }

  // Password Management Endpoints
  @Post('users/:id/reset-password')
  @ApiOperation({ summary: 'Send password reset OTP to user' })
  async resetUserPassword(@Param('id') userId: string) {
    const result = await this.adminService.resetUserPassword(userId);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Password reset OTP sent successfully',
    };
  }

  @Post('users/:id/resend-verification')
  @ApiOperation({ summary: 'Resend verification email to user' })
  async resendVerificationEmail(@Param('id') userId: string) {
    const result = await this.adminService.resendVerificationEmail(userId);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Verification email sent successfully',
    };
  }

  // Export Endpoint
  @Get('users/export/csv')
  @ApiOperation({ summary: 'Export users to CSV' })
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="users.csv"')
  async exportUsers(@Query() query: UserQueryDto) {
    return await this.adminService.exportUsers(query);
  }

  // Statistics Endpoints
  @Get('stats')
  @ApiOperation({ summary: 'Get dashboard statistics' })
  async getStats() {
    const stats = await this.adminService.getEnhancedStats();
    return {
      statusCode: HttpStatus.OK,
      data: stats,
      message: 'Statistics retrieved successfully',
    };
  }

  @Get('stats/overview')
  @ApiOperation({ summary: 'Get enhanced dashboard overview' })
  async getEnhancedStats() {
    const stats = await this.adminService.getEnhancedStats();
    return {
      statusCode: HttpStatus.OK,
      data: stats,
      message: 'Enhanced statistics retrieved successfully',
    };
  }
}
