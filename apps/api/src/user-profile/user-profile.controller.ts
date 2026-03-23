import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  HttpStatus,
  Patch,
  Post,
  Req,
  UploadedFile,
  UseGuards,
  UseInterceptors,
  ParseFilePipe,
  MaxFileSizeValidator,
  FileTypeValidator,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { ApiTags, ApiBearerAuth, ApiOperation, ApiConsumes } from '@nestjs/swagger';
import { JwtAuthGuard } from '@app/common/guards/jwt.auth.guard';
import { OtpType } from '@app/common/constants/otp-type.enum';
import { validateImageMagicBytes } from '@app/common/util/file-validation.util';
import { AuthenticatedRequest } from '@app/common/interfaces/authenticated-request.interface';
import { UserProfileService } from './user-profile.service';
import { ChangePasswordDto, DeleteAccountDto, NotificationPreferencesDto, UpdateProfileDto } from './dtos';

@ApiTags('User Profile')
@Controller('user/profile')
export class UserProfileController {
  constructor(private readonly userProfileService: UserProfileService) {}

  @Get()
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user profile' })
  async getProfile(@Req() req: AuthenticatedRequest) {
    const profile = await this.userProfileService.getProfile(req.user.uuid);
    return {
      statusCode: HttpStatus.OK,
      data: profile,
      message: 'Profile retrieved successfully',
    };
  }

  @Patch()
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update current user profile' })
  async updateProfile(@Req() req: AuthenticatedRequest, @Body() dto: UpdateProfileDto) {
    const profile = await this.userProfileService.updateProfile(
      req.user.uuid,
      dto,
    );
    return {
      statusCode: HttpStatus.OK,
      data: profile,
      message: 'Profile updated successfully',
    };
  }

  @Post('change-password/send-otp')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Send OTP for password change verification' })
  async sendChangePasswordOtp(@Req() req: AuthenticatedRequest, @Body('currentPassword') currentPassword: string) {
    if (!currentPassword) {
      throw new BadRequestException('Current password is required');
    }
    await this.userProfileService.verifyPasswordForUser(req.user.uuid, currentPassword);
    await this.userProfileService.sendOtpForProfile(
      req.user.email,
      OtpType.CHANGE_PASSWORD,
    );
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'Verification code sent to your email',
    };
  }

  @Post('change-password')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Change password for current user' })
  async changePassword(@Req() req: AuthenticatedRequest, @Body() dto: ChangePasswordDto) {
    await this.userProfileService.changePassword(req.user.uuid, dto);
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'Password changed successfully',
    };
  }

  @Get('notification-preferences')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get notification preferences' })
  async getNotificationPreferences(@Req() req: AuthenticatedRequest) {
    const prefs = await this.userProfileService.getNotificationPreferences(
      req.user.uuid,
    );
    return {
      statusCode: HttpStatus.OK,
      data: prefs,
      message: 'Notification preferences retrieved successfully',
    };
  }

  @Patch('notification-preferences')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update notification preferences' })
  async updateNotificationPreferences(
    @Req() req: AuthenticatedRequest,
    @Body() dto: NotificationPreferencesDto,
  ) {
    const prefs = await this.userProfileService.updateNotificationPreferences(
      req.user.uuid,
      dto,
    );
    return {
      statusCode: HttpStatus.OK,
      data: prefs,
      message: 'Notification preferences updated successfully',
    };
  }

  @Post('picture')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @UseInterceptors(FileInterceptor('file'))
  @ApiConsumes('multipart/form-data')
  @ApiOperation({ summary: 'Upload profile picture' })
  async uploadProfilePicture(
    @Req() req: AuthenticatedRequest,
    @UploadedFile(
      new ParseFilePipe({
        validators: [
          new MaxFileSizeValidator({ maxSize: 5 * 1024 * 1024 }), // 5MB
          new FileTypeValidator({ fileType: /(jpeg|jpg|png|webp)$/i }),
        ],
      }),
    )
    file: Express.Multer.File,
  ) {
    // Validate file magic bytes match claimed type
    validateImageMagicBytes(file);

    const result = await this.userProfileService.uploadProfilePicture(
      req.user.uuid,
      file,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Profile picture uploaded successfully',
    };
  }

  @Delete('picture')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Remove profile picture' })
  async removeProfilePicture(@Req() req: AuthenticatedRequest) {
    const result = await this.userProfileService.removeProfilePicture(
      req.user.uuid,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Profile picture removed successfully',
    };
  }

  @Post('delete-account/send-otp')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Send OTP for account deletion verification' })
  async sendDeleteAccountOtp(@Req() req: AuthenticatedRequest, @Body('password') password: string) {
    if (!password) {
      throw new BadRequestException('Password is required');
    }
    await this.userProfileService.verifyPasswordForUser(req.user.uuid, password);
    await this.userProfileService.sendOtpForProfile(
      req.user.email,
      OtpType.DELETE_ACCOUNT,
    );
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'Verification code sent to your email',
    };
  }

  @Post('delete-account')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete current user account (30-day grace period)' })
  async deleteAccount(@Req() req: AuthenticatedRequest, @Body() dto: DeleteAccountDto) {
    const result = await this.userProfileService.deleteAccount(req.user.uuid, dto);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Account scheduled for deletion. You have 30 days to reactivate.',
    };
  }

  @Post('reactivate')
  @ApiOperation({ summary: 'Reactivate a deleted account within grace period' })
  async reactivateAccount(
    @Body('email') email: string,
    @Body('password') password: string,
  ) {
    if (!email || !password) {
      throw new BadRequestException('Email and password are required');
    }
    const result = await this.userProfileService.reactivateAccount(email, password);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Account reactivated successfully',
    };
  }
}
