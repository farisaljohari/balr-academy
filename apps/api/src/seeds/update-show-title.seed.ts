import { DataSource } from 'typeorm';
import { config } from 'dotenv';

config();

/**
 * This script updates all existing drills to have showTitle = true
 * Run with: npx ts-node src/seeds/update-show-title.seed.ts
 */
async function updateShowTitle() {
  const dataSource = new DataSource({
    type: 'postgres',
    host: process.env.AZURE_POSTGRESQL_HOST,
    port: parseInt(process.env.AZURE_POSTGRESQL_PORT || '5432'),
    username: process.env.AZURE_POSTGRESQL_USER,
    password: process.env.AZURE_POSTGRESQL_PASSWORD,
    database: process.env.AZURE_POSTGRESQL_DATABASE,
    ssl: process.env.AZURE_POSTGRESQL_SSL === 'true' ? {
      rejectUnauthorized: false,
    } : undefined,
  });

  try {
    console.log('Connecting to database...');
    await dataSource.initialize();
    console.log('Connected!');

    console.log('Updating drills with null showTitle to true...');
    const result = await dataSource.query(
      `UPDATE drill SET show_title = true WHERE show_title IS NULL`
    );

    console.log(`✓ Updated ${result[1]} drills`);

    console.log('Verifying update...');
    const nullCount = await dataSource.query(
      `SELECT COUNT(*) FROM drill WHERE show_title IS NULL`
    );
    console.log(`Drills with null showTitle: ${nullCount[0].count}`);

    const trueCount = await dataSource.query(
      `SELECT COUNT(*) FROM drill WHERE show_title = true`
    );
    console.log(`Drills with showTitle = true: ${trueCount[0].count}`);

    const falseCount = await dataSource.query(
      `SELECT COUNT(*) FROM drill WHERE show_title = false`
    );
    console.log(`Drills with showTitle = false: ${falseCount[0].count}`);

    await dataSource.destroy();
    console.log('\n✓ Done!');
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }
}

updateShowTitle();
