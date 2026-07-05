import { Injectable } from '@nestjs/common';

export interface GraphNode {
  id: string;
  lat: number;
  lng: number;
}

export interface GraphEdge {
  fromNodeId: string;
  toNodeId: string;
  distanceMeters: number;
  isBidirectional: boolean;
}

export interface PathResult {
  nodeSequence: GraphNode[];
  totalDistanceMeters: number;
}

@Injectable()
export class PathfindingService {
  dijkstra(
    nodes: GraphNode[],
    edges: GraphEdge[],
    fromId: string,
    toId: string,
  ): PathResult | null {
    const nodeMap = new Map<string, GraphNode>(nodes.map((n) => [n.id, n]));

    // Build adjacency list, expanding bidirectional edges
    const adjacency = new Map<string, Array<{ toId: string; distance: number }>>();
    for (const node of nodes) {
      adjacency.set(node.id, []);
    }
    for (const edge of edges) {
      adjacency.get(edge.fromNodeId)?.push({ toId: edge.toNodeId, distance: edge.distanceMeters });
      if (edge.isBidirectional) {
        adjacency
          .get(edge.toNodeId)
          ?.push({ toId: edge.fromNodeId, distance: edge.distanceMeters });
      }
    }

    const dist = new Map<string, number>();
    const prev = new Map<string, string | null>();
    for (const node of nodes) {
      dist.set(node.id, Infinity);
      prev.set(node.id, null);
    }
    dist.set(fromId, 0);

    // Min-heap implemented as a sorted insertion queue
    // Sufficient for the demo graph scale (21 nodes, 20 edges)
    const queue: Array<{ id: string; cost: number }> = [{ id: fromId, cost: 0 }];

    while (queue.length > 0) {
      queue.sort((a, b) => a.cost - b.cost);
      const current = queue.shift()!;

      if (current.id === toId) break;
      if (current.cost > (dist.get(current.id) ?? Infinity)) continue;

      for (const neighbor of adjacency.get(current.id) ?? []) {
        const newCost = current.cost + neighbor.distance;
        if (newCost < (dist.get(neighbor.toId) ?? Infinity)) {
          dist.set(neighbor.toId, newCost);
          prev.set(neighbor.toId, current.id);
          queue.push({ id: neighbor.toId, cost: newCost });
        }
      }
    }

    if (!isFinite(dist.get(toId) ?? Infinity)) {
      return null;
    }

    // Reconstruct path by walking backwards through prev pointers
    const reversePath: string[] = [];
    let cursor: string | null = toId;
    while (cursor !== null) {
      reversePath.push(cursor);
      cursor = prev.get(cursor) ?? null;
    }
    const nodeSequence = reversePath
      .reverse()
      .map((id) => nodeMap.get(id))
      .filter((n): n is GraphNode => n !== undefined);

    return {
      nodeSequence,
      totalDistanceMeters: Math.round((dist.get(toId) ?? 0) * 10) / 10,
    };
  }
}
