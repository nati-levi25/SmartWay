import { Injectable, Logger, NestMiddleware } from '@nestjs/common';
import { NextFunction, Request, Response } from 'express';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class RequestIdMiddleware implements NestMiddleware {
  private readonly logger = new Logger('HTTP');

  use(req: Request, res: Response, next: NextFunction): void {
    const requestId = (req.headers['x-request-id'] as string | undefined) ?? uuidv4();
    const correlationId = (req.headers['x-correlation-id'] as string | undefined) ?? requestId;

    req.requestId = requestId;
    req.correlationId = correlationId;

    res.setHeader('X-Request-ID', requestId);
    res.setHeader('X-Correlation-ID', correlationId);

    const start = Date.now();

    res.on('finish', () => {
      const durationMs = Date.now() - start;
      this.logger.log(
        JSON.stringify({
          requestId,
          correlationId,
          method: req.method,
          url: req.url,
          statusCode: res.statusCode,
          durationMs,
          userAgent: req.get('user-agent') ?? null,
          ip: req.ip ?? null,
        }),
      );
    });

    next();
  }
}
