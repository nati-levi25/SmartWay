import { HttpException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { FloorsService } from '../../floors/floors.service';
import { FloorResponseDto } from '../../floors/dto/floor-response.dto';
import { NavigationEdgeRepository } from '../navigation-edge.repository';
import { NavigationNodeRepository } from '../navigation-node.repository';
import { NavigationService } from '../navigation.service';
import { PathfindingService, GraphNode, GraphEdge, PathResult } from '../pathfinding.service';
import { NavigationNodeResponseDto } from '../dto/navigation-node-response.dto';

const FLOOR_ID = 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012';
const NODE_A = 'f1b00001-0001-4000-8000-000000000001';
const NODE_B = 'f1b00006-0006-4000-8000-000000000006';

const mockFloor = (): FloorResponseDto => ({
  id: FLOOR_ID,
  venueId: 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901',
  level: 0,
  name: 'Ground Floor',
  nameI18n: {},
  floorPlanUrl: '/static/floor-plans/navismart-demo-mall-ground.svg',
  isActive: true,
  sortOrder: 0,
  createdAt: '2026-07-03T12:00:00Z',
  updatedAt: '2026-07-03T12:00:00Z',
});

const mockOriginNode = (): NavigationNodeResponseDto => ({
  id: NODE_A,
  nodeType: 'entrance',
  poiId: 'e1a00001-0001-4e2a-9b3c-f8d2a5c7e901',
  label: 'Main Entrance',
  lat: 32.07338,
  lng: 34.7921,
  isOrigin: true,
  isAccessible: true,
});

const mockGraphNodes = (): GraphNode[] => [
  { id: NODE_A, lat: 32.07338, lng: 34.7921 },
  { id: NODE_B, lat: 32.07401, lng: 34.79287 },
];

const mockGraphEdges = (): GraphEdge[] => [
  { fromNodeId: NODE_A, toNodeId: NODE_B, distanceMeters: 83, isBidirectional: true },
];

const mockPathResult = (): PathResult => ({
  nodeSequence: mockGraphNodes(),
  totalDistanceMeters: 83,
});

describe('NavigationService', () => {
  let service: NavigationService;
  let floorsService: jest.Mocked<FloorsService>;
  let nodeRepository: jest.Mocked<NavigationNodeRepository>;
  let edgeRepository: jest.Mocked<NavigationEdgeRepository>;
  let pathfindingService: jest.Mocked<PathfindingService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        NavigationService,
        { provide: FloorsService, useValue: { getById: jest.fn() } },
        {
          provide: NavigationNodeRepository,
          useValue: { findOriginsByFloorId: jest.fn(), findGraphNodesByFloorId: jest.fn() },
        },
        {
          provide: NavigationEdgeRepository,
          useValue: { findGraphEdgesByFloorId: jest.fn() },
        },
        { provide: PathfindingService, useValue: { dijkstra: jest.fn() } },
      ],
    }).compile();

    service = module.get<NavigationService>(NavigationService);
    floorsService = module.get(FloorsService);
    nodeRepository = module.get(NavigationNodeRepository);
    edgeRepository = module.get(NavigationEdgeRepository);
    pathfindingService = module.get(PathfindingService);
  });

  describe('getOriginNodes', () => {
    it('verifies floor exists then returns origin nodes', async () => {
      floorsService.getById.mockResolvedValue(mockFloor());
      nodeRepository.findOriginsByFloorId.mockResolvedValue([mockOriginNode()]);

      const result = await service.getOriginNodes(FLOOR_ID);

      expect(floorsService.getById).toHaveBeenCalledWith(FLOOR_ID);
      expect(result).toHaveLength(1);
      expect(result[0].label).toBe('Main Entrance');
    });

    it('propagates FLOOR_NOT_FOUND from floorsService', async () => {
      floorsService.getById.mockRejectedValue(
        new HttpException({ code: 'FLOOR_NOT_FOUND', message: 'Not found' }, 404),
      );

      await expect(service.getOriginNodes(FLOOR_ID)).rejects.toMatchObject({
        response: { code: 'FLOOR_NOT_FOUND' },
      });
    });
  });

  describe('getRoute', () => {
    beforeEach(() => {
      floorsService.getById.mockResolvedValue(mockFloor());
      nodeRepository.findGraphNodesByFloorId.mockResolvedValue(mockGraphNodes());
      edgeRepository.findGraphEdgesByFloorId.mockResolvedValue(mockGraphEdges());
    });

    it('returns a route DTO on success', async () => {
      pathfindingService.dijkstra.mockReturnValue(mockPathResult());

      const result = await service.getRoute(FLOOR_ID, NODE_A, NODE_B);

      expect(result.fromNodeId).toBe(NODE_A);
      expect(result.toNodeId).toBe(NODE_B);
      expect(result.distanceMeters).toBe(83);
      expect(result.path).toHaveLength(2);
      expect(result.path[0]).toMatchObject({ lat: 32.07338, lng: 34.7921 });
    });

    it('throws ROUTE_SAME_ORIGIN_DESTINATION when from equals to', async () => {
      await expect(service.getRoute(FLOOR_ID, NODE_A, NODE_A)).rejects.toMatchObject({
        response: { code: 'ROUTE_SAME_ORIGIN_DESTINATION' },
      });
      expect(pathfindingService.dijkstra).not.toHaveBeenCalled();
    });

    it('throws NODE_NOT_FOUND when fromNodeId is not in the floor graph', async () => {
      await expect(service.getRoute(FLOOR_ID, 'unknown-node', NODE_B)).rejects.toMatchObject({
        response: { code: 'NODE_NOT_FOUND' },
      });
    });

    it('throws NODE_NOT_FOUND when toNodeId is not in the floor graph', async () => {
      await expect(service.getRoute(FLOOR_ID, NODE_A, 'unknown-node')).rejects.toMatchObject({
        response: { code: 'NODE_NOT_FOUND' },
      });
    });

    it('throws ROUTE_NOT_FOUND when Dijkstra returns null', async () => {
      pathfindingService.dijkstra.mockReturnValue(null);

      await expect(service.getRoute(FLOOR_ID, NODE_A, NODE_B)).rejects.toMatchObject({
        response: { code: 'ROUTE_NOT_FOUND' },
      });
    });

    it('propagates FLOOR_NOT_FOUND before any graph loading', async () => {
      floorsService.getById.mockRejectedValue(
        new HttpException({ code: 'FLOOR_NOT_FOUND', message: 'Not found' }, 404),
      );

      await expect(service.getRoute(FLOOR_ID, NODE_A, NODE_B)).rejects.toMatchObject({
        response: { code: 'FLOOR_NOT_FOUND' },
      });
      expect(nodeRepository.findGraphNodesByFloorId).not.toHaveBeenCalled();
    });
  });
});
