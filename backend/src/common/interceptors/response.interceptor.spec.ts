import { ExecutionContext } from '@nestjs/common';
import { of } from 'rxjs';
import { ResponseInterceptor } from './response.interceptor';

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

function makeContext(requestOverrides: Record<string, unknown> = {}): ExecutionContext {
  const request = { ...requestOverrides };
  return {
    switchToHttp: () => ({ getRequest: () => request }),
  } as unknown as ExecutionContext;
}

describe('ResponseInterceptor', () => {
  let interceptor: ResponseInterceptor<unknown>;

  beforeEach(() => {
    interceptor = new ResponseInterceptor();
  });

  it('should be defined', () => {
    expect(interceptor).toBeDefined();
  });

  it('should wrap response data in the standard envelope', (done) => {
    const mockHandler = { handle: () => of({ id: '1', name: 'test venue' }) };
    const ctx = makeContext();

    interceptor.intercept(ctx, mockHandler).subscribe((result) => {
      expect(result.data).toEqual({ id: '1', name: 'test venue' });
      expect(result.error).toBeNull();
      done();
    });
  });

  it('should use the requestId set by middleware when present', (done) => {
    const requestId = '11111111-1111-4111-8111-111111111111';
    const correlationId = '22222222-2222-4222-8222-222222222222';
    const ctx = makeContext({ requestId, correlationId });
    const mockHandler = { handle: () => of('any') };

    interceptor.intercept(ctx, mockHandler).subscribe((result) => {
      expect(result.meta.requestId).toBe(requestId);
      expect(result.meta.correlationId).toBe(correlationId);
      done();
    });
  });

  it('should generate a uuid requestId when middleware has not set one', (done) => {
    const mockHandler = { handle: () => of('any') };
    const ctx = makeContext();

    interceptor.intercept(ctx, mockHandler).subscribe((result) => {
      expect(result.meta.requestId).toMatch(UUID_REGEX);
      expect(result.meta.correlationId).toMatch(UUID_REGEX);
      expect(new Date(result.meta.timestamp).toISOString()).toBe(result.meta.timestamp);
      done();
    });
  });

  it('should pass null data through correctly', (done) => {
    const mockHandler = { handle: () => of(null) };
    const ctx = makeContext();

    interceptor.intercept(ctx, mockHandler).subscribe((result) => {
      expect(result.data).toBeNull();
      expect(result.error).toBeNull();
      done();
    });
  });
});
