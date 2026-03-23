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
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { AuthenticatedRequest } from '../../libs/common/src/interfaces/authenticated-request.interface';
import { NotificationsService } from './notifications.service';
import { RegisterDeviceTokenDto } from './dtos/register-device-token.dto';
import { UnregisterDeviceTokenDto } from './dtos/unregister-device-token.dto';

@ApiTags('Notifications')
@Controller('notifications')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Post('device-token')
  @ApiOperation({ summary: 'Register a device token for push notifications' })
  async registerDeviceToken(
    @Body() dto: RegisterDeviceTokenDto,
    @Req() req: AuthenticatedRequest,
  ) {
    const deviceToken = await this.notificationsService.registerDeviceToken(
      req.user.uuid,
      dto.token,
      dto.platform,
    );
    return {
      statusCode: HttpStatus.CREATED,
      data: { uuid: deviceToken.uuid },
      message: 'Device token registered successfully',
    };
  }

  @Delete('device-token')
  @ApiOperation({ summary: 'Unregister a device token' })
  async unregisterDeviceToken(
    @Body() dto: UnregisterDeviceTokenDto,
    @Req() req: AuthenticatedRequest,
  ) {
    await this.notificationsService.unregisterDeviceToken(
      req.user.uuid,
      dto.token,
    );
    return {
      statusCode: HttpStatus.OK,
      message: 'Device token unregistered successfully',
    };
  }

  @Get()
  @ApiOperation({ summary: 'Get user notifications (paginated)' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  async getNotifications(
    @Req() req: AuthenticatedRequest,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const result = await this.notificationsService.getUserNotifications(
      req.user.uuid,
      page ? parseInt(page) : 1,
      limit ? parseInt(limit) : 20,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result.notifications,
      pagination: result.pagination,
      message: 'Notifications retrieved successfully',
    };
  }

  @Get('unread-count')
  @ApiOperation({ summary: 'Get unread notification count' })
  async getUnreadCount(@Req() req: AuthenticatedRequest) {
    const count = await this.notificationsService.getUnreadCount(
      req.user.uuid,
    );
    return {
      statusCode: HttpStatus.OK,
      data: { count },
      message: 'Unread count retrieved successfully',
    };
  }

  @Patch('read-all')
  @ApiOperation({ summary: 'Mark all notifications as read' })
  async markAllAsRead(@Req() req: AuthenticatedRequest) {
    await this.notificationsService.markAllAsRead(req.user.uuid);
    return {
      statusCode: HttpStatus.OK,
      message: 'All notifications marked as read',
    };
  }

  @Patch(':id/read')
  @ApiOperation({ summary: 'Mark a notification as read' })
  async markAsRead(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    await this.notificationsService.markAsRead(req.user.uuid, id);
    return {
      statusCode: HttpStatus.OK,
      message: 'Notification marked as read',
    };
  }
}
