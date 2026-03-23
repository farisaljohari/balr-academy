import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import * as bodyParser from 'body-parser';
import rateLimit from 'express-rate-limit';
import helmet from 'helmet';
import { setupSwaggerAuthentication } from '../libs/common/src/util/user-auth.swagger.utils';
import { AuthModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AuthModule);

  app.use(bodyParser.json({ limit: '50mb' }));
  app.use(bodyParser.urlencoded({ limit: '50mb', extended: true }));

  const isProduction = process.env.NODE_ENV === 'production';
  const corsOrigins = process.env.CORS_ORIGINS;

  if (isProduction && !corsOrigins) {
    console.error('❌ CORS_ORIGINS env var is required in production');
    process.exit(1);
  }

  const allowedOrigins = corsOrigins
    ? corsOrigins.split(',').map((o) => o.trim())
    : null;

  app.enableCors({
    origin: allowedOrigins ?? true, // true reflects the request origin (safe for dev)
    methods: ['GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true,
  });

  // Global rate limit: 500 requests per 5 minutes
  app.use(
    rateLimit({
      windowMs: 5 * 60 * 1000,
      max: 500,
    }),
  );

  // Strict rate limit for sensitive auth endpoints: 10 requests per minute
  const authRateLimit = rateLimit({
    windowMs: 60 * 1000, // 1 minute
    max: 10,
    message: {
      statusCode: 429,
      message: 'Too many requests. Please try again later.',
    },
    standardHeaders: true,
    legacyHeaders: false,
  });

  app.use('/v1/authentication/user/login', authRateLimit);
  app.use('/v1/authentication/user/send-otp', authRateLimit);
  app.use('/v1/authentication/user/verify-otp', authRateLimit);
  app.use('/v1/authentication/user/reset-password', authRateLimit);
  app.use('/v1/authentication/user/signup', authRateLimit);
  app.use('/v1/user/profile/reactivate', authRateLimit);
  app.use('/v1/user/profile/delete-account/send-otp', authRateLimit);
  app.use('/v1/user/profile/change-password/send-otp', authRateLimit);

  app.use(
    helmet({
      contentSecurityPolicy: false,
    }),
  );

  setupSwaggerAuthentication(app);

  app.useGlobalPipes(
    new ValidationPipe({
      transform: true,
      transformOptions: { enableImplicitConversion: true },
      whitelist: true,
      forbidNonWhitelisted: true,
    }),
  );

  const port = process.env.PORT || 3000;
  console.log(`🚀 Server starting on port ${port}`);
  await app.listen(port, '0.0.0.0');
}

bootstrap();
