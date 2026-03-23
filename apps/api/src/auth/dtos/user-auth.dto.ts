import { GenderEnum } from '@app/common/constants/gender.enum';
import { PositionEnum } from '@app/common/constants/position.enum';
import { ApiProperty } from '@nestjs/swagger';
import {
  Equals,
  IsBoolean,
  IsDateString,
  IsEmail,
  IsEnum,
  IsNotEmpty,
  IsOptional,
  IsString,
  MinLength,
  MaxLength,
  Matches,
} from 'class-validator';

export class UserSignUpDto {
  @ApiProperty({ description: 'email', required: true })
  @IsEmail()
  @IsNotEmpty()
  public email: string;

  @ApiProperty({ description: 'password', required: true })
  @IsString()
  @IsNotEmpty()
  @MinLength(8, { message: 'Password must be at least 8 characters' })
  @Matches(/[A-Z]/, { message: 'Password must contain at least one uppercase letter' })
  @Matches(/[a-z]/, { message: 'Password must contain at least one lowercase letter' })
  @Matches(/[0-9]/, { message: 'Password must contain at least one number' })
  public password: string;

  @ApiProperty({ description: 'OTP code for email verification', required: true })
  @IsString()
  @IsNotEmpty()
  public otpCode: string;

  @ApiProperty({ description: 'full name', required: true })
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  public fullName: string;

  @ApiProperty({
    description: 'Date of birth (YYYY-MM-DD)',
    required: true,
    example: '2000-05-21',
  })
  @IsNotEmpty()
  @IsDateString()
  public dateOfBirth: string;

  @ApiProperty({
    description: 'Player position',
    required: true,
    enum: PositionEnum,
    enumName: 'PositionEnum',
  })
  @IsNotEmpty()
  @IsEnum(PositionEnum)
  public position: PositionEnum;

  @ApiProperty({
    description: 'Gender',
    required: false,
    enum: GenderEnum,
    enumName: 'GenderEnum',
  })
  @IsOptional()
  @IsEnum(GenderEnum)
  public gender?: GenderEnum;

  @ApiProperty({
    description: 'Country (ISO 3166-1 alpha-2 code)',
    required: false,
    example: 'SA',
  })
  @IsOptional()
  @IsString()
  @Matches(/^[A-Z]{2}$/, { message: 'Country must be a valid ISO 3166-1 alpha-2 code (e.g. SA, US)' })
  public country?: string;

  @ApiProperty({
    description: 'User agreed to the policy',
    required: true,
    example: true,
  })
  @IsBoolean()
  @Equals(true, { message: 'policyAgreement must be true to register' })
  public policyAgreement: boolean;
}
