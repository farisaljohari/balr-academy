import { Controller, Get, Post, Patch, Delete, Body, Param, UseGuards, UseInterceptors, UploadedFile, BadRequestException } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiConsumes } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';
import { DrillsService } from './drills.service';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { S3Service } from '../s3/s3.service';
import { validateVideoMagicBytes } from '../../libs/common/src/util/file-validation.util';
import { CreateDrillDto, UpdateDrillDto } from './dtos';

@ApiTags('Drills')
@Controller('drills')
export class DrillsController {
  constructor(
    private readonly drillsService: DrillsService,
    private readonly s3Service: S3Service,
  ) {}

  // Protected endpoints (require authentication)
  @Get('categories')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  async getAllCategories() {
    const categories = await this.drillsService.getAllCategories();
    return {
      statusCode: 200,
      data: categories,
      message: 'Categories retrieved successfully',
    };
  }

  @Get('categories/:id/drills')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  async getDrillsByCategory(@Param('id') id: string) {
    const drills = await this.drillsService.getDrillsByCategory(id);
    return {
      statusCode: 200,
      data: drills,
      message: 'Drills retrieved successfully',
    };
  }

  // Admin-only endpoints
  @Post('categories')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async createCategory(@Body() data: { title: string; image: string }) {
    const category = await this.drillsService.createCategory(data);
    return {
      statusCode: 201,
      data: category,
      message: 'Category created successfully',
    };
  }

  @Patch('categories/:id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async updateCategory(@Param('id') id: string, @Body() data: { title?: string; image?: string }) {
    const category = await this.drillsService.updateCategory(id, data);
    return {
      statusCode: 200,
      data: category,
      message: 'Category updated successfully',
    };
  }

  @Delete('categories/:id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async deleteCategory(@Param('id') id: string) {
    await this.drillsService.deleteCategory(id);
    return {
      statusCode: 200,
      message: 'Category deleted successfully',
    };
  }

  @Post('/')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async createDrill(@Body() data: CreateDrillDto) {
    const drill = await this.drillsService.createDrill(data);
    return {
      statusCode: 201,
      data: drill,
      message: 'Drill created successfully',
    };
  }

  @Patch('reorder')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async reorderDrills(@Body() data: { drills: Array<{ id: string; sortOrder: number }> }) {
    await this.drillsService.updateDrillsOrder(data.drills);
    return {
      statusCode: 200,
      message: 'Drills reordered successfully',
    };
  }

  @Patch(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async updateDrill(@Param('id') id: string, @Body() data: UpdateDrillDto) {
    const drill = await this.drillsService.updateDrill(id, data);
    return {
      statusCode: 200,
      data: drill,
      message: 'Drill updated successfully',
    };
  }

  @Delete(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async deleteDrill(@Param('id') id: string) {
    await this.drillsService.deleteDrill(id);
    return {
      statusCode: 200,
      message: 'Drill deleted successfully',
    };
  }

  @Post('upload-video')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  @ApiConsumes('multipart/form-data')
  @UseInterceptors(FileInterceptor('video'))
  async uploadVideo(@UploadedFile() file: Express.Multer.File) {
    if (!file) {
      throw new BadRequestException('No video file uploaded');
    }

    // Validate file type (only video files)
    const allowedMimeTypes = ['video/mp4', 'video/mpeg', 'video/quicktime', 'video/x-msvideo', 'video/webm'];
    if (!allowedMimeTypes.includes(file.mimetype)) {
      throw new BadRequestException('Invalid file type. Only video files are allowed.');
    }

    // Validate file magic bytes match claimed type
    validateVideoMagicBytes(file);

    const videoUrl = await this.s3Service.uploadVideo(file);
    return {
      statusCode: 201,
      data: { videoUrl },
      message: 'Video uploaded successfully',
    };
  }

  // ==========================================
  // Multipart Upload Endpoints for Large Videos
  // ==========================================

  @Post('upload-video/multipart/initiate')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async initiateMultipartUpload(
    @Body() data: { fileExtension: string; mimeType: string },
  ) {
    // Validate file type
    const allowedMimeTypes = ['video/mp4', 'video/mpeg', 'video/quicktime', 'video/x-msvideo', 'video/webm'];
    if (!allowedMimeTypes.includes(data.mimeType)) {
      throw new BadRequestException('Invalid file type. Only video files are allowed.');
    }

    const result = await this.s3Service.initiateMultipartUpload(
      data.fileExtension,
      data.mimeType,
    );

    return {
      statusCode: 200,
      data: result,
      message: 'Multipart upload initiated',
    };
  }

  @Post('upload-video/multipart/presign-part')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async getPresignedPartUrl(
    @Body() data: { key: string; uploadId: string; partNumber: number },
  ) {
    const presignedUrl = await this.s3Service.generatePresignedUploadUrl(
      data.key,
      data.uploadId,
      data.partNumber,
    );

    return {
      statusCode: 200,
      data: { presignedUrl },
      message: 'Presigned URL generated',
    };
  }

  @Post('upload-video/multipart/complete')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async completeMultipartUpload(
    @Body()
    data: {
      key: string;
      uploadId: string;
      parts: Array<{ PartNumber: number; ETag: string }>;
    },
  ) {
    const videoUrl = await this.s3Service.completeMultipartUpload(
      data.key,
      data.uploadId,
      data.parts,
    );

    return {
      statusCode: 200,
      data: { videoUrl },
      message: 'Video uploaded successfully',
    };
  }
}
