import { ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsOptional,
  IsString,
  IsEnum,
  IsDateString,
  MaxLength,
  Matches,
} from 'class-validator';
import { PositionEnum } from '@app/common/constants/position.enum';
import { GenderEnum } from '@app/common/constants/gender.enum';

export class UpdateProfileDto {
  @ApiPropertyOptional({ description: 'User full name' })
  @IsOptional()
  @IsString()
  @MaxLength(100)
  fullName?: string;

  @ApiPropertyOptional({ description: 'Date of birth (YYYY-MM-DD)' })
  @IsOptional()
  @IsDateString()
  dateOfBirth?: string;

  @ApiPropertyOptional({
    description: 'Playing position',
    enum: PositionEnum,
  })
  @IsOptional()
  @IsEnum(PositionEnum)
  position?: PositionEnum;

  @ApiPropertyOptional({ description: 'Gender', enum: GenderEnum })
  @IsOptional()
  @IsEnum(GenderEnum)
  gender?: GenderEnum;

  @ApiPropertyOptional({ description: 'Country (ISO 3166-1 alpha-2 code)', example: 'SA' })
  @IsOptional()
  @IsString()
  @Matches(/^[A-Z]{2}$/, { message: 'Country must be a valid ISO 3166-1 alpha-2 code (e.g. SA, US)' })
  country?: string;
}
