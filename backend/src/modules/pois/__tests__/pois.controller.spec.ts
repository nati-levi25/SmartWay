import { Test, TestingModule } from '@nestjs/testing';
import { HttpException } from '@nestjs/common';
import { PoisController } from '../pois.controller';
import { PoisService } from '../pois.service';
import { PoiResponseDto } from '../dto/poi-response.dto';

const VENUE_ID = 'b1e7f3a2-0001-0000-0000-000000000001';
const FLOOR_ID = 'b1e7f3a2-0002-0000-0000-000000000001';
const POI_ID = 'b1e7f3a2-0003-0000-0000-000000000001';

const mockPoi = (): PoiResponseDto => ({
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
});

describe('PoisController', () => {
  let controller: PoisController;
  let poisService: jest.Mocked<PoisService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [PoisController],
      providers: [
        {
          provide: PoisService,
          useValue: { getById: jest.fn(), getByFloorId: jest.fn() },
        },
      ],
    }).compile();

    controller = module.get<PoisController>(PoisController);
    poisService = module.get(PoisService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('getById', () => {
    it('should return a poi by id', async () => {
      poisService.getById.mockResolvedValue(mockPoi());
      const result = await controller.getById(POI_ID);
      expect(result.id).toBe(POI_ID);
      expect(poisService.getById).toHaveBeenCalledWith(POI_ID);
    });

    it('should propagate not-found exception from service', async () => {
      poisService.getById.mockRejectedValue(
        new HttpException({ code: 'POI_NOT_FOUND', message: 'Not found' }, 404),
      );
      await expect(controller.getById('bad-id')).rejects.toThrow(HttpException);
    });
  });
});
