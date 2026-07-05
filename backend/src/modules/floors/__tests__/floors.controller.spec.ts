import { Test, TestingModule } from '@nestjs/testing';
import { HttpException } from '@nestjs/common';
import { FloorsController } from '../floors.controller';
import { FloorsService } from '../floors.service';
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

describe('FloorsController', () => {
  let controller: FloorsController;
  let floorsService: jest.Mocked<FloorsService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [FloorsController],
      providers: [
        {
          provide: FloorsService,
          useValue: { getById: jest.fn(), getPois: jest.fn(), getByVenueId: jest.fn() },
        },
      ],
    }).compile();

    controller = module.get<FloorsController>(FloorsController);
    floorsService = module.get(FloorsService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('getById', () => {
    it('should return a floor by id', async () => {
      floorsService.getById.mockResolvedValue(mockFloor());
      const result = await controller.getById(FLOOR_ID);
      expect(result.id).toBe(FLOOR_ID);
      expect(floorsService.getById).toHaveBeenCalledWith(FLOOR_ID);
    });

    it('should propagate not-found exception from service', async () => {
      floorsService.getById.mockRejectedValue(
        new HttpException({ code: 'FLOOR_NOT_FOUND', message: 'Not found' }, 404),
      );
      await expect(controller.getById('bad-id')).rejects.toThrow(HttpException);
    });
  });

  describe('getPois', () => {
    it('should return pois for a floor', async () => {
      floorsService.getPois.mockResolvedValue([mockPoi()]);
      const result = await controller.getPois(FLOOR_ID);
      expect(result).toHaveLength(1);
      expect(floorsService.getPois).toHaveBeenCalledWith(FLOOR_ID);
    });
  });
});
