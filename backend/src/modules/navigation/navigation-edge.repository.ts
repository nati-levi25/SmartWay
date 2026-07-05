import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { GraphEdge } from './pathfinding.service';

interface EdgeRow {
  from_node_id: string;
  to_node_id: string;
  distance_meters: number;
  is_bidirectional: boolean;
}

@Injectable()
export class NavigationEdgeRepository {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  async findGraphEdgesByFloorId(floorId: string): Promise<GraphEdge[]> {
    const rows = await this.dataSource.query<EdgeRow[]>(
      `SELECT from_node_id, to_node_id, distance_meters, is_bidirectional
       FROM navigation_edges
       WHERE floor_id = $1`,
      [floorId],
    );
    return rows.map((r) => ({
      fromNodeId: r.from_node_id,
      toNodeId: r.to_node_id,
      distanceMeters: Number(r.distance_meters),
      isBidirectional: r.is_bidirectional,
    }));
  }
}
