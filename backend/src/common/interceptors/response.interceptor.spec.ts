import { of } from 'rxjs';
import { ResponseInterceptor } from './response.interceptor';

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

    interceptor.intercept({} as never, mockHandler).subscribe((result) => {
      expect(result.data).toEqual({ id: '1', name: 'test venue' });
      expect(result.error).toBeNull();
      done();
    });
  });

  it('should include a uuid requestId and ISO timestamp in meta', (done) => {
    const mockHandler = { handle: () => of('any') };

    interceptor.intercept({} as never, mockHandler).subscribe((result) => {
      expect(result.meta.requestId).toMatch(
        /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i,
      );
      expect(new Date(result.meta.timestamp).toISOString()).toBe(result.meta.timestamp);
      done();
    });
  });

  it('should pass null data through correctly', (done) => {
    const mockHandler = { handle: () => of(null) };

    interceptor.intercept({} as never, mockHandler).subscribe((result) => {
      expect(result.data).toBeNull();
      expect(result.error).toBeNull();
      done();
    });
  });
});
