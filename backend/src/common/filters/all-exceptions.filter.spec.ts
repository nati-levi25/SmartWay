import { ArgumentsHost, HttpException, HttpStatus } from '@nestjs/common';
import { AllExceptionsFilter } from './all-exceptions.filter';

const makeHost = (
  responseMock: { status: jest.Mock; json: jest.Mock },
  requestMock: Record<string, unknown> = {},
): ArgumentsHost =>
  ({
    switchToHttp: jest.fn().mockReturnValue({
      getResponse: jest.fn().mockReturnValue(responseMock),
      getRequest: jest.fn().mockReturnValue(requestMock),
    }),
  }) as unknown as ArgumentsHost;

describe('AllExceptionsFilter', () => {
  let filter: AllExceptionsFilter;
  let responseMock: { status: jest.Mock; json: jest.Mock };

  beforeEach(() => {
    filter = new AllExceptionsFilter();
    responseMock = {
      status: jest.fn().mockReturnThis(),
      json: jest.fn(),
    };
  });

  it('should be defined', () => {
    expect(filter).toBeDefined();
  });

  describe('unknown exceptions', () => {
    it('should return 500 with INTERNAL_ERROR for non-HttpException', () => {
      filter.catch(new Error('crash'), makeHost(responseMock));

      expect(responseMock.status).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);
      const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
      expect(body.data).toBeNull();
      expect((body.error as Record<string, unknown>).code).toBe('INTERNAL_ERROR');
      expect((body.error as Record<string, unknown>).message).toBe('An unexpected error occurred');
    });

    it('should include requestId and ISO timestamp in meta', () => {
      filter.catch(new Error('crash'), makeHost(responseMock));

      const { meta } = responseMock.json.mock.calls[0][0] as { meta: Record<string, string> };
      expect(typeof meta.requestId).toBe('string');
      expect(meta.requestId.length).toBeGreaterThan(0);
      expect(new Date(meta.timestamp).toISOString()).toBe(meta.timestamp);
    });
  });

  describe('HttpException — string response', () => {
    it('should use the string as the error message', () => {
      filter.catch(
        new HttpException('Resource not found', HttpStatus.NOT_FOUND),
        makeHost(responseMock),
      );

      expect(responseMock.status).toHaveBeenCalledWith(HttpStatus.NOT_FOUND);
      const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
      expect((body.error as Record<string, unknown>).message).toBe('Resource not found');
    });
  });

  describe('HttpException — object response', () => {
    it('should use the provided code from the exception body', () => {
      filter.catch(
        new HttpException(
          { code: 'VENUE_NOT_FOUND', message: 'Venue not found' },
          HttpStatus.NOT_FOUND,
        ),
        makeHost(responseMock),
      );

      const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
      expect((body.error as Record<string, unknown>).code).toBe('VENUE_NOT_FOUND');
      expect((body.error as Record<string, unknown>).message).toBe('Venue not found');
    });

    it('should include details when present in the exception body', () => {
      filter.catch(
        new HttpException(
          { code: 'VALIDATION_FAILED', message: 'Invalid input', details: { field: 'email' } },
          HttpStatus.BAD_REQUEST,
        ),
        makeHost(responseMock),
      );

      const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
      expect((body.error as Record<string, unknown>).details).toEqual({ field: 'email' });
    });

    it('should sanitize message for 500 status even with object response body', () => {
      filter.catch(
        new HttpException({ message: 'sensitive db error' }, HttpStatus.INTERNAL_SERVER_ERROR),
        makeHost(responseMock),
      );

      const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
      expect((body.error as Record<string, unknown>).message).toBe('An unexpected error occurred');
    });

    it.each([
      [400, 'VALIDATION_ERROR'],
      [401, 'UNAUTHORIZED'],
      [403, 'FORBIDDEN'],
      [404, 'NOT_FOUND'],
      [409, 'CONFLICT'],
      [422, 'UNPROCESSABLE'],
      [429, 'RATE_LIMIT_EXCEEDED'],
      [418, 'INTERNAL_ERROR'],
    ])(
      'should derive code %s from status %i when no code in response body',
      (status, expectedCode) => {
        filter.catch(new HttpException({ message: 'error' }, status), makeHost(responseMock));

        const body = responseMock.json.mock.calls[0][0] as Record<string, unknown>;
        expect((body.error as Record<string, unknown>).code).toBe(expectedCode);
      },
    );
  });
});
