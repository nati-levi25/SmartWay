import { HttpException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { PoisService } from '../pois.service';
import { PoisRepository } from '../pois.repository';
import { PoiResponseDto } from '../dto/poi-response.dto';

const VENUE_ID = 'b1e7f3a2-0001-0000-0000-000000000001';
const FLOOR_ID = 'b1e7f3a2-0002-0000-0000-000000000001';
const POI_ID = 'b1e7f3a2-0003-0000-0000-000000000001';

const mockPoi = (overrides: Partial<PoiResponseDto> = {}): PoiResponseDto => ({
  id: POI_ID,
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
  ...overrides,
});

describe('PoisService', () => {
  let service: PoisService;
  let poisRepository: jest.Mocked<PoisRepository>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        PoisService,
        {
          provide: PoisRepository,
          useValue: { findByFloorId: jest.fn(), findById: jest.fn() },
        },
      ],
    }).compile();

    service = module.get<PoisService>(PoisService);
    poisRepository = module.get(PoisRepository);
  });

  describe('getByFloorId', () => {
    it('should return all pois for a floor', async () => {
      poisRepository.findByFloorId.mockResolvedValue([
        mockPoi({ name: 'Main Entrance' }),
        mockPoi({ id: 'b1e7f3a2-0003-0000-0000-000000000002', name: 'Starbucks' }),
      ]);
      const result = await service.getByFloorId(FLOOR_ID);
      expect(result).toHaveLength(2);
      expect(result[0].name).toBe('Main Entrance');
    });

    it('should return empty array when floor has no pois', async () => {
      poisRepository.findByFloorId.mockResolvedValue([]);
      const result = await service.getByFloorId(FLOOR_ID);
      expect(result).toEqual([]);
    });
  });

  describe('getById', () => {
    it('should return a poi when it exists', async () => {
      poisRepository.findById.mockResolvedValue(mockPoi());
      const result = await service.getById(POI_ID);
      expect(result.id).toBe(POI_ID);
      expect(result.category).toBe('entrance');
    });

    it('should throw POI_NOT_FOUND when poi does not exist', async () => {
      poisRepository.findById.mockResolvedValue(null);
      await expect(service.getById('non-existent-id')).rejects.toThrow(HttpException);
      await expect(service.getById('non-existent-id')).rejects.toMatchObject({
        response: { code: 'POI_NOT_FOUND' },
      });
    });
  });
});
