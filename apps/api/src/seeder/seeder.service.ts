import { Injectable, OnApplicationBootstrap, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';
import { ImprovesEntity } from '../../libs/common/src/modules/improves/entities/improves.entity';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import * as argon2 from 'argon2';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class SeederService implements OnApplicationBootstrap {
  private readonly logger = new Logger(SeederService.name);

  constructor(
    @InjectRepository(UserEntity)
    private readonly userRepository: Repository<UserEntity>,
    @InjectRepository(ImprovesEntity)
    private readonly improvesRepository: Repository<ImprovesEntity>,
    private readonly configService: ConfigService,
  ) {}

  async onApplicationBootstrap() {
    this.logger.log('🌱 Running database seeders...');
    await this.seedSuperAdmin();
    await this.seedImproves();
  }

  private async seedSuperAdmin() {
    try {
      // Super Admin credentials
      const superAdminEmail = this.configService.get<string>('SUPER_ADMIN_EMAIL');
      const superAdminPassword = this.configService.get<string>('SUPER_ADMIN_PASSWORD');

      if (!superAdminEmail || !superAdminPassword) {
        this.logger.warn('⚠️ SUPER_ADMIN_EMAIL and SUPER_ADMIN_PASSWORD env vars required — skipping super admin seed');
        return;
      }

      // Check if super admin already exists
      const existingAdmin = await this.userRepository.findOne({
        where: { email: superAdminEmail },
      });

      if (existingAdmin) {
        // Update existing admin to ensure it's verified and active
        await this.userRepository.update(
          { email: superAdminEmail },
          {
            isUserVerified: true,
            isActive: true,
            role: UserRole.SUPER_ADMIN,
          },
        );

        this.logger.log(`✅ Super Admin already exists and updated`);
        this.logger.log(`📧 Email: ${superAdminEmail}`);
        this.logger.log(`🔐 Role: ${UserRole.SUPER_ADMIN}`);
        return;
      }

      // Hash password
      const hashedPassword = await argon2.hash(superAdminPassword);

      // Create Super Admin
      const superAdmin = this.userRepository.create({
        email: superAdminEmail,
        password: hashedPassword,
        fullName: 'Super Administrator',
        role: UserRole.SUPER_ADMIN,
        isUserVerified: true,
        isActive: true,
        policyAgreement: true,
      });

      await this.userRepository.save(superAdmin);

      this.logger.log('');
      this.logger.log('✅ =====================================');
      this.logger.log('✅ Super Admin Created Successfully!');
      this.logger.log('✅ =====================================');
      this.logger.log('');
      this.logger.log(`📧 Email: ${superAdminEmail}`);
      this.logger.log(`🔐 Role: ${UserRole.SUPER_ADMIN}`);
      this.logger.log(`👤 Name: ${superAdmin.fullName}`);
      this.logger.log(`🆔 UUID: ${superAdmin.uuid}`);
      this.logger.log('');
      this.logger.log('⚠️  IMPORTANT: Change the password after first login!');
      this.logger.log('');
    } catch (error) {
      this.logger.error('❌ Error seeding super admin:', error.message);
    }
  }

  private async seedImproves() {
    try {
      const defaultImproves = [
        { name: 'Touch', icon: '⚽' },
        { name: 'Coordination', icon: '🤸' },
        { name: 'Speed', icon: '⚡' },
        { name: 'Passing', icon: '🎯' },
        { name: 'Dribbling', icon: '🏃' },
        { name: 'Shooting', icon: '🥅' },
        { name: 'Control', icon: '🎮' },
        { name: 'Agility', icon: '💨' },
        { name: 'Balance', icon: '⚖️' },
        { name: 'First Touch', icon: '👟' },
      ];

      for (const improve of defaultImproves) {
        const existing = await this.improvesRepository.findOne({
          where: { name: improve.name },
        });

        if (!existing) {
          const newImprove = this.improvesRepository.create(improve);
          await this.improvesRepository.save(newImprove);
          this.logger.log(`✅ Created improve: ${improve.name}`);
        }
      }

      this.logger.log('✅ Improves seeded successfully');
    } catch (error) {
      this.logger.error('❌ Error seeding improves:', error.message);
    }
  }
}
