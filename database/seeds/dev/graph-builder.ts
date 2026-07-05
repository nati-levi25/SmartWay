/**
 * Typed Graph Builder for the NaviSmart Demo Mall navigation graph.
 *
 * Coordinate system:
 *   The demo mall occupies the bounding box:
 *     SW corner: lng=34.79104, lat=32.07333
 *     NE corner: lng=34.79316, lat=32.07468
 *
 *   1° latitude  ≈ 111,000 m
 *   1° longitude ≈  94,000 m at this latitude
 *
 * Graph topology (ground floor, single corridor level):
 *
 *   E-W corridor (lat ≈ 32.07401):
 *     Parking-Entrance — Restrooms-W — Starbucks — JCT-WEST — Info-Desk
 *     — Elevator — JCT-EAST — City-Pharmacy — Restrooms-E
 *
 *   N-S spine (lng ≈ 34.7921):
 *     Main-Entrance — JCT-SPINE-SOUTH — Info-Desk
 *     — JCT-SPINE-FOOD — Food-Court — JCT-SPINE-NORTH — North-Exit
 *
 *   South-west sub-corridor (off JCT-WEST going south):
 *     JCT-WEST — JCT-SW — Mode-Fashion
 *                JCT-SW — JCT-ATM — ATM
 *
 *   South-east sub-corridor (off JCT-EAST going south):
 *     JCT-EAST — JCT-SE — iZone-Electronics
 */

export enum NavNodeType {
  ENTRANCE = 'entrance',
  EXIT = 'exit',
  SHOP = 'shop',
  JUNCTION = 'junction',
  RESTROOM = 'restroom',
  ATM = 'atm',
  ELEVATOR = 'elevator',
  ESCALATOR = 'escalator',
  STAIRS = 'stairs',
}

export interface NodeDefinition {
  id: string;
  nodeType: NavNodeType;
  poiId: string | null;
  label: string | null;
  lat: number;
  lng: number;
  isOrigin: boolean;
  isAccessible: boolean;
}

export interface EdgeDefinition {
  fromNodeId: string;
  toNodeId: string;
  distanceMeters: number;
  isBidirectional: boolean;
  isAccessible: boolean;
}

export interface NavigationGraph {
  floorId: string;
  nodes: NodeDefinition[];
  edges: EdgeDefinition[];
}

// ─── POI IDs (fixed so navigation_nodes.poi_id FK can reference them) ──────
export const DEMO_POI_IDS = {
  MAIN_ENTRANCE: 'e1a00001-0001-4e2a-9b3c-f8d2a5c7e901',
  NORTH_EXIT: 'e1a00002-0002-4e2a-9b3c-f8d2a5c7e901',
  INFO_DESK: 'e1a00003-0003-4e2a-9b3c-f8d2a5c7e901',
  FOOD_COURT: 'e1a00004-0004-4e2a-9b3c-f8d2a5c7e901',
  STARBUCKS: 'e1a00005-0005-4e2a-9b3c-f8d2a5c7e901',
  CITY_PHARMACY: 'e1a00006-0006-4e2a-9b3c-f8d2a5c7e901',
  IZONE: 'e1a00007-0007-4e2a-9b3c-f8d2a5c7e901',
  MODE_FASHION: 'e1a00008-0008-4e2a-9b3c-f8d2a5c7e901',
  RESTROOMS_WEST: 'e1a00009-0009-4e2a-9b3c-f8d2a5c7e901',
  RESTROOMS_EAST: 'e1a00010-0010-4e2a-9b3c-f8d2a5c7e901',
  ATM: 'e1a00011-0011-4e2a-9b3c-f8d2a5c7e901',
  ELEVATOR: 'e1a00012-0012-4e2a-9b3c-f8d2a5c7e901',
} as const;

// ─── Navigation Node IDs ─────────────────────────────────────────────────────
const N = {
  // POI-linked nodes
  MAIN_ENTRANCE: 'f1b00001-0001-4000-8000-000000000001',
  NORTH_EXIT: 'f1b00002-0002-4000-8000-000000000002',
  INFO_DESK: 'f1b00003-0003-4000-8000-000000000003',
  FOOD_COURT: 'f1b00004-0004-4000-8000-000000000004',
  STARBUCKS: 'f1b00005-0005-4000-8000-000000000005',
  CITY_PHARMACY: 'f1b00006-0006-4000-8000-000000000006',
  IZONE: 'f1b00007-0007-4000-8000-000000000007',
  MODE_FASHION: 'f1b00008-0008-4000-8000-000000000008',
  RESTROOMS_WEST: 'f1b00009-0009-4000-8000-000000000009',
  RESTROOMS_EAST: 'f1b00010-0010-4000-8000-000000000010',
  ATM: 'f1b00011-0011-4000-8000-000000000011',
  ELEVATOR: 'f1b00012-0012-4000-8000-000000000012',
  // Junction nodes
  JCT_SPINE_SOUTH: 'f1b00013-0013-4000-8000-000000000013',
  JCT_SPINE_FOOD: 'f1b00014-0014-4000-8000-000000000014',
  JCT_SPINE_NORTH: 'f1b00015-0015-4000-8000-000000000015',
  JCT_WEST: 'f1b00016-0016-4000-8000-000000000016',
  JCT_EAST: 'f1b00017-0017-4000-8000-000000000017',
  JCT_SW: 'f1b00018-0018-4000-8000-000000000018',
  JCT_SE: 'f1b00019-0019-4000-8000-000000000019',
  JCT_ATM: 'f1b00020-0020-4000-8000-000000000020',
  // Standalone entrance node
  PARKING_ENTRANCE: 'f1b00021-0021-4000-8000-000000000021',
} as const;

export { N as NAV_NODE_IDS };

class GraphBuilder {
  private readonly nodes: NodeDefinition[] = [];
  private readonly edges: EdgeDefinition[] = [];

  node(
    id: string,
    nodeType: NavNodeType,
    lat: number,
    lng: number,
    options: {
      poiId?: string;
      label?: string;
      isOrigin?: boolean;
      isAccessible?: boolean;
    } = {},
  ): this {
    this.nodes.push({
      id,
      nodeType,
      poiId: options.poiId ?? null,
      label: options.label ?? null,
      lat,
      lng,
      isOrigin: options.isOrigin ?? false,
      isAccessible: options.isAccessible ?? true,
    });
    return this;
  }

  edge(fromId: string, toId: string, distanceMeters: number, accessible = true): this {
    this.edges.push({
      fromNodeId: fromId,
      toNodeId: toId,
      distanceMeters: Math.round(distanceMeters * 10) / 10,
      isBidirectional: true,
      isAccessible: accessible,
    });
    return this;
  }

  build(floorId: string): NavigationGraph {
    return { floorId, nodes: [...this.nodes], edges: [...this.edges] };
  }
}

/**
 * Builds the complete navigation graph for the NaviSmart Demo Mall ground floor.
 * All distances are computed from WGS-84 coordinates using the flat-earth approximation
 * (accurate to <0.1% over the ~200m building footprint).
 */
export function buildDemoGraph(floorId: string): NavigationGraph {
  const P = DEMO_POI_IDS;

  return new GraphBuilder()
    // ── POI-linked nodes ────────────────────────────────────────────────────
    .node(N.MAIN_ENTRANCE, NavNodeType.ENTRANCE, 32.07338, 34.79210, {
      poiId: P.MAIN_ENTRANCE,
      label: 'Main Entrance',
      isOrigin: true,
    })
    .node(N.NORTH_EXIT, NavNodeType.EXIT, 32.07463, 34.79210, {
      poiId: P.NORTH_EXIT,
      label: 'North Entrance',
      isOrigin: true,
    })
    .node(N.INFO_DESK, NavNodeType.JUNCTION, 32.07401, 34.79210, {
      poiId: P.INFO_DESK,
      label: 'Information Desk',
    })
    .node(N.FOOD_COURT, NavNodeType.SHOP, 32.07444, 34.79210, {
      poiId: P.FOOD_COURT,
      label: 'Food Court',
    })
    .node(N.STARBUCKS, NavNodeType.SHOP, 32.07401, 34.79132, {
      poiId: P.STARBUCKS,
      label: 'Starbucks',
    })
    .node(N.CITY_PHARMACY, NavNodeType.SHOP, 32.07401, 34.79287, {
      poiId: P.CITY_PHARMACY,
      label: 'City Pharmacy',
    })
    .node(N.IZONE, NavNodeType.SHOP, 32.07375, 34.79287, {
      poiId: P.IZONE,
      label: 'iZone Electronics',
    })
    .node(N.MODE_FASHION, NavNodeType.SHOP, 32.07370, 34.79132, {
      poiId: P.MODE_FASHION,
      label: 'Mode Fashion',
    })
    .node(N.RESTROOMS_WEST, NavNodeType.RESTROOM, 32.07401, 34.79117, {
      poiId: P.RESTROOMS_WEST,
      label: 'Restrooms (West)',
    })
    .node(N.RESTROOMS_EAST, NavNodeType.RESTROOM, 32.07401, 34.79303, {
      poiId: P.RESTROOMS_EAST,
      label: 'Restrooms (East)',
    })
    .node(N.ATM, NavNodeType.ATM, 32.07355, 34.79179, {
      poiId: P.ATM,
      label: 'ATM',
    })
    .node(N.ELEVATOR, NavNodeType.ELEVATOR, 32.07401, 34.79250, {
      poiId: P.ELEVATOR,
      label: 'Elevator',
    })

    // ── Junction nodes ──────────────────────────────────────────────────────
    .node(N.JCT_SPINE_SOUTH, NavNodeType.JUNCTION, 32.07350, 34.79210)
    .node(N.JCT_SPINE_FOOD, NavNodeType.JUNCTION, 32.07430, 34.79210)
    .node(N.JCT_SPINE_NORTH, NavNodeType.JUNCTION, 32.07456, 34.79210)
    .node(N.JCT_WEST, NavNodeType.JUNCTION, 32.07401, 34.79149)
    .node(N.JCT_EAST, NavNodeType.JUNCTION, 32.07401, 34.79265)
    .node(N.JCT_SW, NavNodeType.JUNCTION, 32.07375, 34.79149)
    .node(N.JCT_SE, NavNodeType.JUNCTION, 32.07375, 34.79265)
    .node(N.JCT_ATM, NavNodeType.JUNCTION, 32.07375, 34.79179)

    // ── Parking Entrance (standalone — no POI) ──────────────────────────────
    .node(N.PARKING_ENTRANCE, NavNodeType.ENTRANCE, 32.07401, 34.79110, {
      label: 'Parking Entrance',
      isOrigin: true,
    })

    // ── Edges: N-S spine ────────────────────────────────────────────────────
    .edge(N.MAIN_ENTRANCE, N.JCT_SPINE_SOUTH, 13)    // 0.00012° lat ≈ 13 m
    .edge(N.JCT_SPINE_SOUTH, N.INFO_DESK, 57)        // 0.00051° lat ≈ 57 m
    .edge(N.INFO_DESK, N.JCT_SPINE_FOOD, 32)         // 0.00029° lat ≈ 32 m
    .edge(N.JCT_SPINE_FOOD, N.FOOD_COURT, 16)        // 0.00014° lat ≈ 16 m
    .edge(N.FOOD_COURT, N.JCT_SPINE_NORTH, 13)       // 0.00012° lat ≈ 13 m
    .edge(N.JCT_SPINE_NORTH, N.NORTH_EXIT, 8)        // 0.00007° lat ≈  8 m

    // ── Edges: E-W corridor (east of Info Desk) ─────────────────────────────
    .edge(N.INFO_DESK, N.ELEVATOR, 38)               // 0.0004° lng ≈ 38 m
    .edge(N.ELEVATOR, N.JCT_EAST, 14)               // 0.00015° lng ≈ 14 m
    .edge(N.JCT_EAST, N.CITY_PHARMACY, 21)          // 0.00022° lng ≈ 21 m
    .edge(N.CITY_PHARMACY, N.RESTROOMS_EAST, 15)    // 0.00016° lng ≈ 15 m

    // ── Edges: E-W corridor (west of Info Desk) ─────────────────────────────
    .edge(N.INFO_DESK, N.JCT_WEST, 57)              // 0.00061° lng ≈ 57 m
    .edge(N.JCT_WEST, N.STARBUCKS, 16)              // 0.00017° lng ≈ 16 m
    .edge(N.STARBUCKS, N.RESTROOMS_WEST, 14)        // 0.00015° lng ≈ 14 m
    .edge(N.RESTROOMS_WEST, N.PARKING_ENTRANCE, 7)  // 0.00007° lng ≈  7 m

    // ── Edges: south-west sub-corridor ──────────────────────────────────────
    .edge(N.JCT_WEST, N.JCT_SW, 29)                 // 0.00026° lat ≈ 29 m
    .edge(N.JCT_SW, N.MODE_FASHION, 17)             // diagonal ≈ 17 m
    .edge(N.JCT_SW, N.JCT_ATM, 28)                 // 0.0003° lng ≈ 28 m
    .edge(N.JCT_ATM, N.ATM, 22)                    // 0.0002° lat ≈ 22 m

    // ── Edges: south-east sub-corridor ──────────────────────────────────────
    .edge(N.JCT_EAST, N.JCT_SE, 29)                // 0.00026° lat ≈ 29 m
    .edge(N.JCT_SE, N.IZONE, 21)                   // 0.00022° lng ≈ 21 m

    .build(floorId);
}
