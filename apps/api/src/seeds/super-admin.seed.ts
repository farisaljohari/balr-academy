import * as argon2 from 'argon2';
import { DataSource } from 'typeorm';
import { UserRole } from '../../libs/common/src/constants/role.enum';
import { UserEntity } from '../../libs/common/src/modules/user/entities/user.entity';

async function seed() {
  // Database connection
  const dataSource = new DataSource({
    type: 'postgres',
    host: process.env.AZURE_POSTGRESQL_HOST || 'localhost',
    port: parseInt(process.env.AZURE_POSTGRESQL_PORT) || 5432,
    username: process.env.AZURE_POSTGRESQL_USER || 'postgres',
    password: process.env.AZURE_POSTGRESQL_PASSWORD,
    database: process.env.AZURE_POSTGRESQL_DATABASE || 'balr_local',
    entities: [UserEntity],
    synchronize: process.env.NODE_ENV === 'development', // Only auto-sync schema in development
  });

  try {
    await dataSource.initialize();
    console.log('📦 Database connected');

    const userRepository = dataSource.getRepository(UserEntity);

    // Super Admin credentials
    const superAdminEmail = process.env.SUPER_ADMIN_EMAIL;
    const superAdminPassword = process.env.SUPER_ADMIN_PASSWORD;

    if (!superAdminEmail || !superAdminPassword) {
      console.error('❌ SUPER_ADMIN_EMAIL and SUPER_ADMIN_PASSWORD env vars are required');
      process.exit(1);
    }

    // Check if super admin already exists
    const existingAdmin = await userRepository.findOne({
      where: { email: superAdminEmail },
    });

    if (existingAdmin) {
      console.log('⚠️  Super Admin already exists! Updating to ensure verified status...');

      // Update existing admin to ensure it's verified and active
      await userRepository.update(
        { email: superAdminEmail },
        {
          isUserVerified: true,
          isActive: true,
          role: UserRole.SUPER_ADMIN,
        }
      );

      console.log('✅ Super Admin updated successfully!');
      console.log(`📧 Email: ${superAdminEmail}`);
      console.log(`👤 Name: ${existingAdmin.fullName}`);
      console.log(`🔐 Role: ${existingAdmin.role}`);
      console.log(`✓ Verified: true`);
      console.log(`✓ Active: true`);
      await dataSource.destroy();
      return;
    }

    // Hash password
    const hashedPassword = await argon2.hash(superAdminPassword);

    // Create Super Admin
    const superAdmin = userRepository.create({
      email: superAdminEmail,
      password: hashedPassword,
      fullName: 'Super Administrator',
      role: UserRole.SUPER_ADMIN,
      isUserVerified: true,
      isActive: true,
      policyAgreement: true,
    });

    await userRepository.save(superAdmin);

    console.log('');
    console.log('✅ =====================================');
    console.log('✅ Super Admin Created Successfully!');
    console.log('✅ =====================================');
    console.log('');
    console.log(`📧 Email: ${superAdminEmail}`);
    console.log(`🔐 Role: ${UserRole.SUPER_ADMIN}`);
    console.log(`👤 Name: ${superAdmin.fullName}`);
    console.log(`🆔 UUID: ${superAdmin.uuid}`);
    console.log('');
    console.log('⚠️  IMPORTANT: Change the password after first login!');
    console.log('');

    await dataSource.destroy();
  } catch (error) {
    console.error('❌ Error seeding super admin:', error);
    process.exit(1);
  }
}

seed();
