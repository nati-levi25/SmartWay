import { PathfindingService, GraphNode, GraphEdge } from '../pathfinding.service';

function node(id: string, lat = 0, lng = 0): GraphNode {
  return { id, lat, lng };
}

function edge(
  fromNodeId: string,
  toNodeId: string,
  distanceMeters: number,
  isBidirectional = true,
): GraphEdge {
  return { fromNodeId, toNodeId, distanceMeters, isBidirectional };
}

describe('PathfindingService', () => {
  let service: PathfindingService;

  beforeEach(() => {
    service = new PathfindingService();
  });

  describe('dijkstra', () => {
    it('finds the only path in a linear 3-node graph', () => {
      const nodes = [node('A', 0, 0), node('B', 1, 0), node('C', 2, 0)];
      const edges = [edge('A', 'B', 10), edge('B', 'C', 20)];

      const result = service.dijkstra(nodes, edges, 'A', 'C');

      expect(result).not.toBeNull();
      expect(result!.nodeSequence.map((n) => n.id)).toEqual(['A', 'B', 'C']);
      expect(result!.totalDistanceMeters).toBe(30);
    });

    it('finds the shortest path when multiple routes exist', () => {
      // A──5──B──5──D
      //  \           |
      //   30────C─10─┘
      const nodes = [node('A'), node('B'), node('C'), node('D')];
      const edges = [edge('A', 'B', 5), edge('B', 'D', 5), edge('A', 'C', 30), edge('C', 'D', 10)];

      const result = service.dijkstra(nodes, edges, 'A', 'D');

      expect(result).not.toBeNull();
      expect(result!.nodeSequence.map((n) => n.id)).toEqual(['A', 'B', 'D']);
      expect(result!.totalDistanceMeters).toBe(10);
    });

    it('returns null when destination is unreachable (disconnected graph)', () => {
      const nodes = [node('A'), node('B'), node('C'), node('D')];
      const edges = [edge('A', 'B', 10), edge('C', 'D', 10)];

      const result = service.dijkstra(nodes, edges, 'A', 'D');

      expect(result).toBeNull();
    });

    it('traverses a bidirectional edge in both directions', () => {
      const nodes = [node('A', 0, 0), node('B', 1, 0), node('C', 2, 0)];
      const edges = [edge('A', 'B', 10), edge('B', 'C', 20)];

      const forward = service.dijkstra(nodes, edges, 'A', 'C');
      const reverse = service.dijkstra(nodes, edges, 'C', 'A');

      expect(forward!.nodeSequence.map((n) => n.id)).toEqual(['A', 'B', 'C']);
      expect(reverse!.nodeSequence.map((n) => n.id)).toEqual(['C', 'B', 'A']);
      expect(forward!.totalDistanceMeters).toBe(reverse!.totalDistanceMeters);
    });

    it('does not traverse a one-way edge in reverse', () => {
      const nodes = [node('A'), node('B'), node('C')];
      const edges = [
        edge('A', 'B', 10, false), // one-way A→B
        edge('B', 'C', 10),
      ];

      expect(service.dijkstra(nodes, edges, 'A', 'C')).not.toBeNull();
      expect(service.dijkstra(nodes, edges, 'C', 'A')).toBeNull();
    });

    it('returns a single-node sequence when from and to are the same', () => {
      const nodes = [node('A', 1, 2)];
      const edges: GraphEdge[] = [];

      const result = service.dijkstra(nodes, edges, 'A', 'A');

      expect(result).not.toBeNull();
      expect(result!.nodeSequence).toHaveLength(1);
      expect(result!.totalDistanceMeters).toBe(0);
    });

    it('prefers lower-cost path across multiple hops', () => {
      // Direct: A──100──E
      // Via: A──1──B──1──C──1──D──1──E = cost 4
      const nodes = [node('A'), node('B'), node('C'), node('D'), node('E')];
      const edges = [
        edge('A', 'E', 100),
        edge('A', 'B', 1),
        edge('B', 'C', 1),
        edge('C', 'D', 1),
        edge('D', 'E', 1),
      ];

      const result = service.dijkstra(nodes, edges, 'A', 'E');

      expect(result!.totalDistanceMeters).toBe(4);
      expect(result!.nodeSequence.map((n) => n.id)).toEqual(['A', 'B', 'C', 'D', 'E']);
    });

    it('returns null when the node list is empty', () => {
      expect(service.dijkstra([], [], 'A', 'B')).toBeNull();
    });

    it('carries correct lat/lng on each node in the sequence', () => {
      const nodes = [node('A', 32.1, 34.1), node('B', 32.2, 34.2)];
      const edges = [edge('A', 'B', 15)];

      const result = service.dijkstra(nodes, edges, 'A', 'B');

      expect(result!.nodeSequence[0]).toMatchObject({ id: 'A', lat: 32.1, lng: 34.1 });
      expect(result!.nodeSequence[1]).toMatchObject({ id: 'B', lat: 32.2, lng: 34.2 });
    });
  });
});
