import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { NavigationNodeResponseDto } from './dto/navigation-node-response.dto';
import { GraphNode } from './pathfinding.service';

interface NodeRow {
  id: string;
  node_type: string;
  poi_id: string | null;
  label: string | null;
  lat: number;
  lng: number;
  is_origin: boolean;
  is_accessible: boolean;
}

function toDto(row: NodeRow): NavigationNodeResponseDto {
  const dto = new NavigationNodeResponseDto();
  dto.id = row.id;
  dto.nodeType = row.node_type;
  dto.poiId = row.poi_id;
  dto.label = row.label;
  dto.lat = Number(row.lat);
  dto.lng = Number(row.lng);
  dto.isOrigin = row.is_origin;
  dto.isAccessible = row.is_accessible;
  return dto;
}

@Injectable()
export class NavigationNodeRepository {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  async findOriginsByFloorId(floorId: string): Promise<NavigationNodeResponseDto[]> {
    const rows = await this.dataSource.query<NodeRow[]>(
      `SELECT id, node_type, poi_id, label, lat, lng, is_origin, is_accessible
       FROM navigation_nodes
       WHERE floor_id = $1 AND is_origin = true
       ORDER BY label ASC`,
      [floorId],
    );
    return rows.map(toDto);
  }

  async findGraphNodesByFloorId(floorId: string): Promise<GraphNode[]> {
    const rows = await this.dataSource.query<Array<{ id: string; lat: number; lng: number }>>(
      `SELECT id, lat, lng FROM navigation_nodes WHERE floor_id = $1`,
      [floorId],
    );
    return rows.map((r) => ({ id: r.id, lat: Number(r.lat), lng: Number(r.lng) }));
  }

  async existsInFloor(nodeId: string, floorId: string): Promise<boolean> {
    const rows = await this.dataSource.query<Array<{ exists: boolean }>>(
      `SELECT EXISTS(SELECT 1 FROM navigation_nodes WHERE id = $1 AND floor_id = $2) AS exists`,
      [nodeId, floorId],
    );
    return rows[0].exists;
  }
}
