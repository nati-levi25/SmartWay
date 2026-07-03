import { HttpException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { VenuesService } from '../venues.service';
import { VenuesRepository } from '../venues.repository';
import { FloorsService } from '../../floors/floors.service';
import { VenueResponseDto } from '../dto/venue-response.dto';
import { FloorResponseDto } from '../../floors/dto/floor-response.dto';

const mockVenue = (): VenueResponseDto => ({
  id: 'b1e7f3a2-0001-0000-0000-000000000001',
  name: 'NaviSmart Demo Mall',
  type: 'mall',
  address: { street: '5 Rothschild Blvd', city: 'Tel Aviv', country: 'IL' },
  timezone: 'Asia/Jerusalem',
  bounds: null,
  settings: {},
  isActive: true,
  createdAt: '2026-07-02T12:00:00Z',
  updatedAt: '2026-07-02T12:00:00Z',
});

const mockFloor = (): FloorResponseDto => ({
  id: 'b1e7f3a2-0002-0000-0000-000000000001',
  venueId: 'b1e7f3a2-0001-0000-0000-000000000001',
  level: 0,
  name: 'Ground Floor',
  nameI18n: {},
  floorPlanUrl: '/static/floor-plans/navismart-demo-mall-ground.svg',
  isActive: true,
  sortOrder: 0,
  createdAt: '2026-07-02T12:00:00Z',
  updatedAt: '2026-07-02T12:00:00Z',
});

describe('VenuesService', () => {
  let service: VenuesService;
  let venuesRepository: jest.Mocked<VenuesRepository>;
  let floorsService: jest.Mocked<FloorsService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        VenuesService,
        {
          provide: VenuesRepository,
          useValue: { findAll: jest.fn(), findById: jest.fn() },
        },
        {
          provide: FloorsService,
          useValue: { getByVenueId: jest.fn(), getById: jest.fn(), getPois: jest.fn() },
        },
      ],
    }).compile();

    service = module.get<VenuesService>(VenuesService);
    venuesRepository = module.get(VenuesRepository);
    floorsService = module.get(FloorsService);
  });

  describe('getAll', () => {
    it('should return an array of venues', async () => {
      venuesRepository.findAll.mockResolvedValue([mockVenue()]);
      const result = await service.getAll();
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('NaviSmart Demo Mall');
    });

    it('should return an empty array when no venues exist', async () => {
      venuesRepository.findAll.mockResolvedValue([]);
      const result = await service.getAll();
      expect(result).toEqual([]);
    });
  });

  describe('getById', () => {
    it('should return a venue when it exists', async () => {
      venuesRepository.findById.mockResolvedValue(mockVenue());
      const result = await service.getById('b1e7f3a2-0001-0000-0000-000000000001');
      expect(result.id).toBe('b1e7f3a2-0001-0000-0000-000000000001');
      expect(result.name).toBe('NaviSmart Demo Mall');
    });

    it('should throw VENUE_NOT_FOUND when venue does not exist', async () => {
      venuesRepository.findById.mockResolvedValue(null);
      await expect(service.getById('non-existent-id')).rejects.toThrow(HttpException);
      await expect(service.getById('non-existent-id')).rejects.toMatchObject({
        response: { code: 'VENUE_NOT_FOUND' },
      });
    });
  });

  describe('getFloors', () => {
    it('should return floors for a valid venue', async () => {
      venuesRepository.findById.mockResolvedValue(mockVenue());
      floorsService.getByVenueId.mockResolvedValue([mockFloor()]);
      const result = await service.getFloors('b1e7f3a2-0001-0000-0000-000000000001');
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('Ground Floor');
    });

    it('should throw VENUE_NOT_FOUND when venue does not exist', async () => {
      venuesRepository.findById.mockResolvedValue(null);
      await expect(service.getFloors('non-existent-id')).rejects.toMatchObject({
        response: { code: 'VENUE_NOT_FOUND' },
      });
    });
  });
});
