import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { join } from 'path';
import { AppModule } from './app.module';
import { AllExceptionsFilter } from './common/filters/all-exceptions.filter';
import { ResponseInterceptor } from './common/interceptors/response.interceptor';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    logger: ['error', 'warn', 'log', 'debug', 'verbose'],
  });

  app.setGlobalPrefix('api/v1');

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: { enableImplicitConversion: true },
    }),
  );

  app.useGlobalFilters(new AllExceptionsFilter());
  app.useGlobalInterceptors(new ResponseInterceptor());

  app.enableCors({
    origin: process.env.CORS_ORIGINS?.split(',') ?? ['http://localhost:3000'],
    credentials: true,
  });

  app.useStaticAssets(join(__dirname, '..', 'public'), { prefix: '/static' });

  const swaggerConfig = new DocumentBuilder()
    .setTitle('NaviSmart API')
    .setDescription(
      'NaviSmart Indoor Navigation Platform — REST API. ' +
        'All timestamps are ISO 8601 UTC. All IDs are UUIDs. ' +
        'Every response includes X-Request-ID and X-Correlation-ID headers.',
    )
    .setVersion('1.0')
    .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'access-token')
    .addServer(`http://localhost:${process.env.PORT ?? 3001}`, 'Local development')
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document, {
    swaggerOptions: { persistAuthorization: true },
    customSiteTitle: 'NaviSmart API Docs',
  });

  const port = process.env.PORT ?? 3001;
  await app.listen(port);
  process.stdout.write(`NaviSmart API running on http://localhost:${port}/api/v1\n`);
  process.stdout.write(`Swagger docs:      http://localhost:${port}/api/docs\n`);
}

void bootstrap();
