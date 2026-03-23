import { Controller, Get, Post, Patch, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ImprovesService } from './improves.service';
import { JwtAuthGuard } from '../../libs/common/src/guards/jwt.auth.guard';
import { RolesGuard } from '../../libs/common/src/guards/roles.guard';
import { Roles } from '../../libs/common/src/decorators/roles.decorator';
import { UserRole } from '../../libs/common/src/constants/role.enum';

@ApiTags('Improves')
@Controller('improves')
export class ImprovesController {
  constructor(private readonly improvesService: ImprovesService) {}

  // Protected endpoints (require authentication)
  @Get('/')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  async getAll() {
    const improves = await this.improvesService.getAll();
    return {
      statusCode: 200,
      data: improves,
      message: 'Improves retrieved successfully',
    };
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  async getById(@Param('id') id: string) {
    const improve = await this.improvesService.getById(id);
    return {
      statusCode: 200,
      data: improve,
      message: 'Improve retrieved successfully',
    };
  }

  // Admin-only endpoints
  @Post('/')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async create(@Body() data: { name: string; icon?: string }) {
    const improve = await this.improvesService.create(data);
    return {
      statusCode: 201,
      data: improve,
      message: 'Improve created successfully',
    };
  }

  @Patch(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async update(@Param('id') id: string, @Body() data: { name?: string; icon?: string }) {
    const improve = await this.improvesService.update(id, data);
    return {
      statusCode: 200,
      data: improve,
      message: 'Improve updated successfully',
    };
  }

  @Delete(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.SUPER_ADMIN)
  @ApiBearerAuth()
  async delete(@Param('id') id: string) {
    await this.improvesService.delete(id);
    return {
      statusCode: 200,
      message: 'Improve deleted successfully',
    };
  }
}
