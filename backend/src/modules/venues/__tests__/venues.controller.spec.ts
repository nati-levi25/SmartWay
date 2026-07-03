import { Test, TestingModule } from '@nestjs/testing';
import { HttpException } from '@nestjs/common';
import { VenuesController } from '../venues.controller';
import { VenuesService } from '../venues.service';
import { VenueResponseDto } from '../dto/venue-response.dto';
import { FloorResponseDto } from '../../floors/dto/floor-response.dto';

const VENUE_ID = 'b1e7f3a2-0001-0000-0000-000000000001';
const FLOOR_ID = 'b1e7f3a2-0002-0000-0000-000000000001';

const mockVenue = (): VenueResponseDto => ({
  id: VENUE_ID,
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

describe('VenuesController', () => {
  let controller: VenuesController;
  let venuesService: jest.Mocked<VenuesService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [VenuesController],
      providers: [
        {
          provide: VenuesService,
          useValue: { getAll: jest.fn(), getById: jest.fn(), getFloors: jest.fn() },
        },
      ],
    }).compile();

    controller = module.get<VenuesController>(VenuesController);
    venuesService = module.get(VenuesService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('getAll', () => {
    it('should return venues from service', async () => {
      venuesService.getAll.mockResolvedValue([mockVenue()]);
      const result = await controller.getAll();
      expect(result).toHaveLength(1);
      expect(venuesService.getAll).toHaveBeenCalledTimes(1);
    });
  });

  describe('getById', () => {
    it('should return a venue by id', async () => {
      venuesService.getById.mockResolvedValue(mockVenue());
      const result = await controller.getById(VENUE_ID);
      expect(result.id).toBe(VENUE_ID);
      expect(venuesService.getById).toHaveBeenCalledWith(VENUE_ID);
    });

    it('should propagate not-found exception from service', async () => {
      venuesService.getById.mockRejectedValue(
        new HttpException({ code: 'VENUE_NOT_FOUND', message: 'Not found' }, 404),
      );
      await expect(controller.getById('bad-id')).rejects.toThrow(HttpException);
    });
  });

  describe('getFloors', () => {
    it('should return floors for a venue', async () => {
      venuesService.getFloors.mockResolvedValue([mockFloor()]);
      const result = await controller.getFloors(VENUE_ID);
      expect(result).toHaveLength(1);
      expect(venuesService.getFloors).toHaveBeenCalledWith(VENUE_ID);
    });
  });
});
