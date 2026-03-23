import {
  Body,
  Controller,
  Delete,
  ForbiddenException,
  Get,
  HttpStatus,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { UserAuthService } from '../services/user-auth.service';
import { UserSignUpDto } from '../dtos/user-auth.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ResponseMessage } from '../../../libs/common/src/response/response.decorator';
import { UserLoginDto } from '../dtos/user-login.dto';
import { ResetPasswordDto, UserOtpDto, VerifyOtpDto } from '../dtos';
import { RefreshTokenGuard } from '@app/common/guards/jwt-refresh.auth.guard';
import { JwtAuthGuard } from '@app/common/guards/jwt.auth.guard';
import { UserRole } from '@app/common/constants/role.enum';
import { AuthenticatedRequest } from '@app/common/interfaces/authenticated-request.interface';

@Controller({
  version: '1',
  path: 'authentication',
})
@ApiTags('Auth')
export class UserAuthController {
  constructor(private readonly userAuthService: UserAuthService) {}

  @ResponseMessage('User Registered Successfully')
  @Post('user/signup')
  async signUp(@Body() userSignUpDto: UserSignUpDto) {
    const signupUser = await this.userAuthService.signUp(userSignUpDto);
    return {
      statusCode: HttpStatus.CREATED,
      data: {
        id: signupUser.uuid,
      },
      message: 'User Registered Successfully',
    };
  }

  @ResponseMessage('user logged in successfully')
  @Post('user/login')
  async userLogin(@Body() data: UserLoginDto, @Req() req: AuthenticatedRequest) {
    const accessToken = await this.userAuthService.userLogin(data, req);
    return {
      statusCode: HttpStatus.CREATED,
      data: accessToken,
      message: 'User Logged in Successfully',
    };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Delete('user/delete/:id')
  async userDelete(@Param('id') id: string, @Req() req: AuthenticatedRequest) {
    // Only allow users to delete their own account OR require SUPER_ADMIN role
    if (req.user.uuid !== id && req.user.role !== UserRole.SUPER_ADMIN) {
      throw new ForbiddenException('You can only delete your own account');
    }

    await this.userAuthService.deleteUser(id);
    return {
      statusCode: HttpStatus.OK,
      data: {
        id,
      },
      message: 'User Deleted Successfully',
    };
  }

  @Post('user/send-otp')
  async sendOtp(@Body() otpDto: UserOtpDto) {
    await this.userAuthService.generateOTP(otpDto);
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'OTP sent successfully',
    };
  }

  @Post('user/verify-otp')
  async verifyOtp(@Body() verifyOtpDto: VerifyOtpDto) {
    await this.userAuthService.verifyOTP(verifyOtpDto);
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'OTP Verified Successfully',
    };
  }

@Post('user/reset-password')
  async resetPassword(@Body() resetPasswordDto: ResetPasswordDto) {
    await this.userAuthService.resetPassword(resetPasswordDto);
    return {
      statusCode: HttpStatus.OK,
      data: {},
      message: 'Password reset successfully',
    };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post('user/logout')
  async userLogout(@Req() req: AuthenticatedRequest) {
    const result = await this.userAuthService.logoutSession(
      req.user.uuid,
      req.user.sessionId,
    );
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'User logged out successfully',
    };
  }

  @ApiBearerAuth()
  @UseGuards(RefreshTokenGuard)
  @Get('refresh-token')
  async refreshToken(@Req() req: AuthenticatedRequest) {
    // Extract token from "Bearer <token>" header
    const authHeader = req.headers.authorization || '';
    const token = authHeader.replace('Bearer ', '');

    const refreshToken = await this.userAuthService.refreshToken(
      req.user.uuid,
      token,
      req.user.sessionId,
    );
    return {
      statusCode: HttpStatus.OK,
      data: refreshToken,
      message: 'Refresh Token added Successfully',
    };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Post('logout-all-devices')
  async logoutAllDevices(@Req() req: AuthenticatedRequest) {
    const result = await this.userAuthService.logoutAllDevices(req.user.uuid);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Successfully logged out from all devices',
    };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Get('active-sessions')
  async getActiveSessions(@Req() req: AuthenticatedRequest) {
    const sessions = await this.userAuthService.getActiveSessions(req.user.uuid);
    return {
      statusCode: HttpStatus.OK,
      data: sessions,
      message: 'Active sessions retrieved successfully',
    };
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @Delete('logout-session/:sessionId')
  async logoutSession(@Req() req: AuthenticatedRequest, @Param('sessionId') sessionId: string) {
    const result = await this.userAuthService.logoutSession(req.user.uuid, sessionId);
    return {
      statusCode: HttpStatus.OK,
      data: result,
      message: 'Session logged out successfully',
    };
  }
}
