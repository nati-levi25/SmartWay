import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { PoiResponseDto } from './dto/poi-response.dto';

interface PoiRow {
  id: string;
  venue_id: string;
  floor_id: string;
  name: string;
  name_i18n: Record<string, string>;
  category: string;
  location: Record<string, unknown>;
  metadata: Record<string, unknown>;
  is_searchable: boolean;
  is_promoted: boolean;
  sort_order: number;
  navigation_node_id: string | null;
  created_at: string;
  updated_at: string;
}

const POI_SELECT = `
  SELECT
    p.id,
    p.venue_id,
    p.floor_id,
    p.name,
    p.name_i18n,
    p.category,
    ST_AsGeoJSON(p.location)::json AS location,
    p.metadata,
    p.is_searchable,
    p.is_promoted,
    p.sort_order,
    n.id AS navigation_node_id,
    p.created_at,
    p.updated_at
  FROM pois p
  LEFT JOIN navigation_nodes n ON n.poi_id = p.id
  WHERE p.deleted_at IS NULL
`;

function toDto(row: PoiRow): PoiResponseDto {
  const dto = new PoiResponseDto();
  dto.id = row.id;
  dto.venueId = row.venue_id;
  dto.floorId = row.floor_id;
  dto.name = row.name;
  dto.nameI18n = row.name_i18n;
  dto.category = row.category;
  dto.location = row.location as unknown as PoiResponseDto['location'];
  dto.metadata = row.metadata;
  dto.isSearchable = row.is_searchable;
  dto.isPromoted = row.is_promoted;
  dto.sortOrder = Number(row.sort_order);
  dto.navigationNodeId = row.navigation_node_id;
  dto.createdAt = row.created_at;
  dto.updatedAt = row.updated_at;
  return dto;
}

@Injectable()
export class PoisRepository {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  async findByFloorId(floorId: string): Promise<PoiResponseDto[]> {
    const rows = await this.dataSource.query<PoiRow[]>(
      `${POI_SELECT} AND p.floor_id = $1 ORDER BY p.sort_order ASC, p.name ASC`,
      [floorId],
    );
    return rows.map(toDto);
  }

  async findById(id: string): Promise<PoiResponseDto | null> {
    const rows = await this.dataSource.query<PoiRow[]>(`${POI_SELECT} AND p.id = $1`, [id]);
    return rows.length > 0 ? toDto(rows[0]) : null;
  }
}
