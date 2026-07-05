import { HttpException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { NavigationController } from '../navigation.controller';
import { NavigationService } from '../navigation.service';
import { NavigationNodeResponseDto } from '../dto/navigation-node-response.dto';
import { RouteResponseDto } from '../dto/route-response.dto';

const FLOOR_ID = 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012';
const FROM_NODE = 'f1b00001-0001-4000-8000-000000000001';
const TO_NODE = 'f1b00006-0006-4000-8000-000000000006';

const mockOriginNode = (): NavigationNodeResponseDto => ({
  id: FROM_NODE,
  nodeType: 'entrance',
  poiId: 'e1a00001-0001-4e2a-9b3c-f8d2a5c7e901',
  label: 'Main Entrance',
  lat: 32.07338,
  lng: 34.7921,
  isOrigin: true,
  isAccessible: true,
});

const mockRoute = (): RouteResponseDto => ({
  fromNodeId: FROM_NODE,
  toNodeId: TO_NODE,
  distanceMeters: 83,
  path: [
    { lat: 32.07338, lng: 34.7921 },
    { lat: 32.07401, lng: 34.79287 },
  ],
});

describe('NavigationController', () => {
  let controller: NavigationController;
  let navigationService: jest.Mocked<NavigationService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [NavigationController],
      providers: [
        {
          provide: NavigationService,
          useValue: { getOriginNodes: jest.fn(), getRoute: jest.fn() },
        },
      ],
    }).compile();

    controller = module.get<NavigationController>(NavigationController);
    navigationService = module.get(NavigationService);
  });

  describe('getOriginNodes', () => {
    it('returns origin nodes from service', async () => {
      navigationService.getOriginNodes.mockResolvedValue([mockOriginNode()]);

      const result = await controller.getOriginNodes(FLOOR_ID);

      expect(navigationService.getOriginNodes).toHaveBeenCalledWith(FLOOR_ID);
      expect(result).toHaveLength(1);
      expect(result[0].label).toBe('Main Entrance');
    });

    it('propagates service exceptions', async () => {
      navigationService.getOriginNodes.mockRejectedValue(
        new HttpException({ code: 'FLOOR_NOT_FOUND', message: 'Not found' }, 404),
      );

      await expect(controller.getOriginNodes(FLOOR_ID)).rejects.toThrow(HttpException);
    });
  });

  describe('getRoute', () => {
    it('returns route from service when both params are present', async () => {
      navigationService.getRoute.mockResolvedValue(mockRoute());

      const result = await controller.getRoute(FLOOR_ID, FROM_NODE, TO_NODE);

      expect(navigationService.getRoute).toHaveBeenCalledWith(FLOOR_ID, FROM_NODE, TO_NODE);
      expect(result.distanceMeters).toBe(83);
      expect(result.path).toHaveLength(2);
    });

    it('throws VALIDATION_ERROR when fromNodeId is missing', async () => {
      await expect(controller.getRoute(FLOOR_ID, undefined, TO_NODE)).rejects.toMatchObject({
        response: { code: 'VALIDATION_ERROR' },
      });
      expect(navigationService.getRoute).not.toHaveBeenCalled();
    });

    it('throws VALIDATION_ERROR when toNodeId is missing', async () => {
      await expect(controller.getRoute(FLOOR_ID, FROM_NODE, undefined)).rejects.toMatchObject({
        response: { code: 'VALIDATION_ERROR' },
      });
    });

    it('propagates service exceptions', async () => {
      navigationService.getRoute.mockRejectedValue(
        new HttpException({ code: 'ROUTE_NOT_FOUND', message: 'No path' }, 404),
      );

      await expect(controller.getRoute(FLOOR_ID, FROM_NODE, TO_NODE)).rejects.toMatchObject({
        response: { code: 'ROUTE_NOT_FOUND' },
      });
    });
  });
});
