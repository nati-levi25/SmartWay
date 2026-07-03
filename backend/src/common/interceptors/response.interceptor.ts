import { Injectable, NestInterceptor, ExecutionContext, CallHandler } from '@nestjs/common';
import { Request } from 'express';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { v4 as uuidv4 } from 'uuid';

export interface ApiResponse<T> {
  data: T;
  meta: {
    requestId: string;
    correlationId: string;
    timestamp: string;
  };
  error: null;
}

@Injectable()
export class ResponseInterceptor<T> implements NestInterceptor<T, ApiResponse<T>> {
  intercept(context: ExecutionContext, next: CallHandler): Observable<ApiResponse<T>> {
    const request = context.switchToHttp().getRequest<Request>();
    const requestId = request.requestId ?? uuidv4();
    const correlationId = request.correlationId ?? requestId;

    return next.handle().pipe(
      map((data) => ({
        data,
        meta: {
          requestId,
          correlationId,
          timestamp: new Date().toISOString(),
        },
        error: null,
      })),
    );
  }
}
