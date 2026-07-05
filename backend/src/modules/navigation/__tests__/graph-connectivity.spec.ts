/**
 * Graph connectivity validation.
 *
 * Verifies that every origin node can reach every POI node in the NaviSmart
 * Demo Mall navigation graph. If any pair is unreachable, the graph builder
 * or graph.fixture.ts has a connectivity defect that must be fixed before
 * Sprint 2 can ship.
 */

import { PathfindingService } from '../pathfinding.service';
import { DEMO_EDGES, DEMO_NODES, N, ORIGIN_NODE_IDS, POI_NODE_IDS } from './graph.fixture';

const ORIGIN_LABELS: Record<string, string> = {
  [N.MAIN_ENTRANCE]: 'Main Entrance',
  [N.NORTH_EXIT]: 'North Entrance',
  [N.PARKING_ENTRANCE]: 'Parking Entrance',
};

const POI_LABELS: Record<string, string> = {
  [N.MAIN_ENTRANCE]: 'Main Entrance',
  [N.NORTH_EXIT]: 'North Exit',
  [N.INFO_DESK]: 'Information Desk',
  [N.FOOD_COURT]: 'Food Court',
  [N.STARBUCKS]: 'Starbucks',
  [N.CITY_PHARMACY]: 'City Pharmacy',
  [N.IZONE]: 'iZone Electronics',
  [N.MODE_FASHION]: 'Mode Fashion',
  [N.RESTROOMS_WEST]: 'Restrooms (West)',
  [N.RESTROOMS_EAST]: 'Restrooms (East)',
  [N.ATM]: 'ATM',
  [N.ELEVATOR]: 'Elevator',
};

describe('Demo graph connectivity', () => {
  const service = new PathfindingService();

  it('has the correct number of nodes (21)', () => {
    expect(DEMO_NODES).toHaveLength(21);
  });

  it('has the correct number of edges (20)', () => {
    expect(DEMO_EDGES).toHaveLength(20);
  });

  it('exposes exactly 3 origin nodes', () => {
    expect(ORIGIN_NODE_IDS).toHaveLength(3);
  });

  it('exposes exactly 12 POI nodes', () => {
    expect(POI_NODE_IDS).toHaveLength(12);
  });

  describe.each(ORIGIN_NODE_IDS)('from origin: %s', (originId) => {
    it.each(POI_NODE_IDS)(
      `${ORIGIN_LABELS[originId as keyof typeof ORIGIN_LABELS] ?? originId} → %s`,
      (poiId) => {
        if (originId === poiId) return; // self-route is always trivially reachable

        const result = service.dijkstra(DEMO_NODES, DEMO_EDGES, originId, poiId);
        const poiLabel = POI_LABELS[poiId as keyof typeof POI_LABELS] ?? poiId;
        const originLabel = ORIGIN_LABELS[originId as keyof typeof ORIGIN_LABELS] ?? originId;

        expect(result).not.toBeNull(
          // jest doesn't support custom message in toBeNull natively, so we throw explicitly
        );

        if (result === null) {
          throw new Error(
            `Graph connectivity defect: cannot route from "${originLabel}" to "${poiLabel}". ` +
              `Check the edge list in graph-builder.ts and graph.fixture.ts.`,
          );
        }

        // Sanity: path starts at origin and ends at destination
        expect(result.nodeSequence[0].id).toBe(originId);
        expect(result.nodeSequence[result.nodeSequence.length - 1].id).toBe(poiId);
        expect(result.totalDistanceMeters).toBeGreaterThan(0);
      },
    );
  });
});
