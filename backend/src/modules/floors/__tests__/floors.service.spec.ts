import { HttpException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { FloorsService } from '../floors.service';
import { FloorsRepository } from '../floors.repository';
import { PoisService } from '../../pois/pois.service';
import { FloorResponseDto } from '../dto/floor-response.dto';
import { PoiResponseDto } from '../../pois/dto/poi-response.dto';

const VENUE_ID = 'b1e7f3a2-0001-0000-0000-000000000001';
const FLOOR_ID = 'b1e7f3a2-0002-0000-0000-000000000001';

const mockFloor = (): FloorResponseDto => ({
  id: FLOOR_ID,
  venueId: VENUE_ID,
  level: 0,
  name: 'Ground Floor',
  nameI18n: {},
  floorPlanUrl: '/static/floor-plans/navismart-demo-mall-ground.svg',
  isActive: true,
  sortOrder: 0,
  createdAt: '2026-07-02T12:00:00Z',
  updatedAt: '2026-07-02T12:00:00Z',
});

const mockPoi = (): PoiResponseDto => ({
  id: 'b1e7f3a2-0003-0000-0000-000000000001',
  venueId: VENUE_ID,
  floorId: FLOOR_ID,
  name: 'Main Entrance',
  nameI18n: {},
  category: 'entrance',
  location: { type: 'Point', coordinates: [34.7921, 32.0734] },
  metadata: {},
  isSearchable: true,
  isPromoted: false,
  sortOrder: 0,
  navigationNodeId: null,
  createdAt: '2026-07-02T12:00:00Z',
  updatedAt: '2026-07-02T12:00:00Z',
});

describe('FloorsService', () => {
  let service: FloorsService;
  let floorsRepository: jest.Mocked<FloorsRepository>;
  let poisService: jest.Mocked<PoisService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FloorsService,
        {
          provide: FloorsRepository,
          useValue: { findByVenueId: jest.fn(), findById: jest.fn() },
        },
        {
          provide: PoisService,
          useValue: { getByFloorId: jest.fn(), getById: jest.fn() },
        },
      ],
    }).compile();

    service = module.get<FloorsService>(FloorsService);
    floorsRepository = module.get(FloorsRepository);
    poisService = module.get(PoisService);
  });

  describe('getByVenueId', () => {
    it('should return floors for a venue', async () => {
      floorsRepository.findByVenueId.mockResolvedValue([mockFloor()]);
      const result = await service.getByVenueId(VENUE_ID);
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('Ground Floor');
    });

    it('should return empty array when venue has no floors', async () => {
      floorsRepository.findByVenueId.mockResolvedValue([]);
      const result = await service.getByVenueId(VENUE_ID);
      expect(result).toEqual([]);
    });
  });

  describe('getById', () => {
    it('should return a floor when it exists', async () => {
      floorsRepository.findById.mockResolvedValue(mockFloor());
      const result = await service.getById(FLOOR_ID);
      expect(result.id).toBe(FLOOR_ID);
      expect(result.level).toBe(0);
    });

    it('should throw FLOOR_NOT_FOUND when floor does not exist', async () => {
      floorsRepository.findById.mockResolvedValue(null);
      await expect(service.getById('non-existent-id')).rejects.toThrow(HttpException);
      await expect(service.getById('non-existent-id')).rejects.toMatchObject({
        response: { code: 'FLOOR_NOT_FOUND' },
      });
    });
  });

  describe('getPois', () => {
    it('should return pois for a valid floor', async () => {
      floorsRepository.findById.mockResolvedValue(mockFloor());
      poisService.getByFloorId.mockResolvedValue([mockPoi()]);
      const result = await service.getPois(FLOOR_ID);
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('Main Entrance');
    });

    it('should throw FLOOR_NOT_FOUND when floor does not exist', async () => {
      floorsRepository.findById.mockResolvedValue(null);
      await expect(service.getPois('non-existent-id')).rejects.toMatchObject({
        response: { code: 'FLOOR_NOT_FOUND' },
      });
    });
  });
});
