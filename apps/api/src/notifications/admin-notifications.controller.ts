import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { NotificationsService } from './notifications.service';
import { MotivationNotificationService } from './motivation-notification.service';
import { UpdateSettingDto } from './dtos/update-setting.dto';
import { SendNotificationDto } from './dtos/send-notification.dto';
import { CreateMotivationContentDto } from './dtos/create-motivation-content.dto';
import { UpdateMotivationContentDto } from './dtos/update-motivation-content.dto';

@ApiTags('Admin - Notifications')
@ApiBearerAuth()
@Controller('notifications/admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.SUPER_ADMIN)
export class AdminNotificationsController {
  constructor(
    private readonly notificationsService: NotificationsService,
    private readonly motivationService: MotivationNotificationService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Get all notifications (admin)' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'type', required: false, type: String })
  @ApiQuery({ name: 'status', required: false, type: String })
  @ApiQuery({ name: 'userId', required: false, type: String })
  async getAllNotifications(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
    @Query('type') type?: string,
    @Query('status') status?: string,
    @Query('userId') userId?: string,
  ) {
    const result = await this.notificationsService.getAllNotifications(
      page ? parseInt(page) : 1,
      limit ? parseInt(limit) : 20,
      type,
      status,
      userId,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result.notifications,
      pagination: result.pagination,
      message: 'Notifications retrieved successfully',
    };
  }

  @Get('settings')
  @ApiOperation({ summary: 'Get notification settings' })
  async getSettings() {
    const settings = await this.notificationsService.getSettings();
    return {
      statusCode: HttpStatus.OK,
      data: settings,
      message: 'Settings retrieved successfully',
    };
  }

  @Patch('settings')
  @ApiOperation({ summary: 'Update a notification setting' })
  async updateSetting(@Body() dto: UpdateSettingDto) {
    await this.notificationsService.updateSetting(dto.key, dto.value);
    return {
      statusCode: HttpStatus.OK,
      message: 'Setting updated successfully',
    };
  }

  @Get('stats')
  @ApiOperation({ summary: 'Get notification statistics' })
  async getStats() {
    const stats = await this.notificationsService.getNotificationStats();
    return {
      statusCode: HttpStatus.OK,
      data: stats,
      message: 'Stats retrieved successfully',
    };
  }

  // ─── Motivation Content Endpoints ───

  @Get('motivation/content')
  @ApiOperation({ summary: 'Get all motivation content' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'ruleType', required: false, type: String })
  async getMotivationContent(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
    @Query('ruleType') ruleType?: string,
  ) {
    const result = await this.motivationService.getMotivationContent(
      page ? parseInt(page) : 1,
      limit ? parseInt(limit) : 20,
      ruleType,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result.items,
      pagination: result.pagination,
      message: 'Motivation content retrieved successfully',
    };
  }

  @Post('motivation/content')
  @ApiOperation({ summary: 'Create motivation content' })
  async createMotivationContent(@Body() dto: CreateMotivationContentDto) {
    const content = await this.motivationService.createMotivationContent(
      dto.title,
      dto.body,
      dto.ruleType,
    );
    return {
      statusCode: HttpStatus.CREATED,
      data: content,
      message: 'Motivation content created successfully',
    };
  }

  @Patch('motivation/content/:id')
  @ApiOperation({ summary: 'Update motivation content' })
  async updateMotivationContent(
    @Param('id') id: string,
    @Body() dto: UpdateMotivationContentDto,
  ) {
    const content = await this.motivationService.updateMotivationContent(id, dto);
    return {
      statusCode: HttpStatus.OK,
      data: content,
      message: 'Motivation content updated successfully',
    };
  }

  @Delete('motivation/content/:id')
  @ApiOperation({ summary: 'Delete motivation content' })
  async deleteMotivationContent(@Param('id') id: string) {
    await this.motivationService.deleteMotivationContent(id);
    return {
      statusCode: HttpStatus.OK,
      message: 'Motivation content deleted successfully',
    };
  }

  @Get('motivation/logs')
  @ApiOperation({ summary: 'Get motivation notification sent history' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'ruleType', required: false, type: String })
  @ApiQuery({ name: 'userId', required: false, type: String })
  async getMotivationLogs(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
    @Query('ruleType') ruleType?: string,
    @Query('userId') userId?: string,
  ) {
    const result = await this.motivationService.getMotivationLogs(
      page ? parseInt(page) : 1,
      limit ? parseInt(limit) : 20,
      ruleType,
      userId,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result.items,
      pagination: result.pagination,
      message: 'Motivation logs retrieved successfully',
    };
  }

  @Get('motivation/stats')
  @ApiOperation({ summary: 'Get motivation notification statistics' })
  async getMotivationStats() {
    const stats = await this.motivationService.getMotivationStats();
    return {
      statusCode: HttpStatus.OK,
      data: stats,
      message: 'Motivation stats retrieved successfully',
    };
  }

  @Post('send')
  @ApiOperation({ summary: 'Send a manual notification to user(s)' })
  async sendNotification(@Body() dto: SendNotificationDto) {
    const result = await this.notificationsService.sendManualNotification({
      title: dto.title,
      body: dto.body,
      userId: dto.userId,
      userIds: dto.userIds,
    });
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: `Notification sent to ${result.sentCount} user(s)`,
    };
  }

  @Patch(':id/send')
  @ApiOperation({ summary: 'Manually dispatch a pending notification' })
  async dispatchNotification(@Param('id') id: string) {
    await this.notificationsService.dispatchSingleNotification(id);
    return {
      statusCode: HttpStatus.OK,
      message: 'Notification dispatched successfully',
    };
  }

  @Get(':id/reference')
  @ApiOperation({ summary: 'Get reference details for a notification' })
  async getNotificationReference(@Param('id') id: string) {
    const reference =
      await this.notificationsService.getNotificationReference(id);
    return {
      statusCode: HttpStatus.OK,
      data: reference,
      message: 'Reference details retrieved',
    };
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a notification' })
  async deleteNotification(@Param('id') id: string) {
    await this.notificationsService.deleteNotification(id);
    return {
      statusCode: HttpStatus.OK,
      message: 'Notification deleted successfully',
    };
  }

  @Get('users-with-tokens')
  @ApiOperation({ summary: 'Get users who have active device tokens' })
  async getUsersWithTokens() {
    const users = await this.notificationsService.getUsersWithDeviceTokens();
    return {
      statusCode: HttpStatus.OK,
      data: users,
      message: 'Users with device tokens retrieved',
    };
  }

  @Get('users/:userId/devices')
  @ApiOperation({ summary: 'Get device tokens for a specific user' })
  async getUserDevices(@Param('userId') userId: string) {
    const devices = await this.notificationsService.getUserDeviceTokens(userId);
    return {
      statusCode: HttpStatus.OK,
      data: devices,
      message: 'User devices retrieved',
    };
  }
}
