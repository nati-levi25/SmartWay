import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { FloorsService } from '../floors/floors.service';
import { NavigationNodeResponseDto } from './dto/navigation-node-response.dto';
import { RouteResponseDto } from './dto/route-response.dto';
import { NavigationEdgeRepository } from './navigation-edge.repository';
import { NavigationNodeRepository } from './navigation-node.repository';
import { PathfindingService } from './pathfinding.service';

@Injectable()
export class NavigationService {
  constructor(
    private readonly nodeRepository: NavigationNodeRepository,
    private readonly edgeRepository: NavigationEdgeRepository,
    private readonly floorsService: FloorsService,
    private readonly pathfindingService: PathfindingService,
  ) {}

  async getOriginNodes(floorId: string): Promise<NavigationNodeResponseDto[]> {
    await this.floorsService.getById(floorId);
    return this.nodeRepository.findOriginsByFloorId(floorId);
  }

  async getRoute(floorId: string, fromNodeId: string, toNodeId: string): Promise<RouteResponseDto> {
    await this.floorsService.getById(floorId);

    if (fromNodeId === toNodeId) {
      throw new HttpException(
        {
          code: 'ROUTE_SAME_ORIGIN_DESTINATION',
          message: 'Origin and destination are the same node',
        },
        HttpStatus.BAD_REQUEST,
      );
    }

    const [nodes, edges] = await Promise.all([
      this.nodeRepository.findGraphNodesByFloorId(floorId),
      this.edgeRepository.findGraphEdgesByFloorId(floorId),
    ]);

    const nodeIds = new Set(nodes.map((n) => n.id));
    if (!nodeIds.has(fromNodeId)) {
      throw new HttpException(
        { code: 'NODE_NOT_FOUND', message: `Node "${fromNodeId}" not found in floor "${floorId}"` },
        HttpStatus.NOT_FOUND,
      );
    }
    if (!nodeIds.has(toNodeId)) {
      throw new HttpException(
        { code: 'NODE_NOT_FOUND', message: `Node "${toNodeId}" not found in floor "${floorId}"` },
        HttpStatus.NOT_FOUND,
      );
    }

    const result = this.pathfindingService.dijkstra(nodes, edges, fromNodeId, toNodeId);
    if (!result) {
      throw new HttpException(
        { code: 'ROUTE_NOT_FOUND', message: 'No navigable path exists between these nodes' },
        HttpStatus.NOT_FOUND,
      );
    }

    const dto = new RouteResponseDto();
    dto.fromNodeId = fromNodeId;
    dto.toNodeId = toNodeId;
    dto.distanceMeters = result.totalDistanceMeters;
    dto.path = result.nodeSequence.map((n) => ({ lat: n.lat, lng: n.lng }));
    return dto;
  }
}
