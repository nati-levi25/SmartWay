import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { FloorResponseDto } from './dto/floor-response.dto';

interface FloorRow {
  id: string;
  venue_id: string;
  level: number;
  name: string;
  name_i18n: Record<string, string>;
  floor_plan_url: string | null;
  is_active: boolean;
  sort_order: number;
  created_at: string;
  updated_at: string;
}

const FLOOR_SELECT = `
  SELECT
    f.id,
    f.venue_id,
    f.level,
    f.name,
    f.name_i18n,
    f.floor_plan_url,
    f.is_active,
    f.sort_order,
    f.created_at,
    f.updated_at
  FROM floors f
  WHERE f.deleted_at IS NULL
`;

function toDto(row: FloorRow): FloorResponseDto {
  const dto = new FloorResponseDto();
  dto.id = row.id;
  dto.venueId = row.venue_id;
  dto.level = Number(row.level);
  dto.name = row.name;
  dto.nameI18n = row.name_i18n;
  dto.floorPlanUrl = row.floor_plan_url;
  dto.isActive = row.is_active;
  dto.sortOrder = Number(row.sort_order);
  dto.createdAt = row.created_at;
  dto.updatedAt = row.updated_at;
  return dto;
}

@Injectable()
export class FloorsRepository {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  async findByVenueId(venueId: string): Promise<FloorResponseDto[]> {
    const rows = await this.dataSource.query<FloorRow[]>(
      `${FLOOR_SELECT} AND f.venue_id = $1 AND f.is_active = true ORDER BY f.sort_order ASC, f.level ASC`,
      [venueId],
    );
    return rows.map(toDto);
  }

  async findById(id: string): Promise<FloorResponseDto | null> {
    const rows = await this.dataSource.query<FloorRow[]>(`${FLOOR_SELECT} AND f.id = $1`, [id]);
    return rows.length > 0 ? toDto(rows[0]) : null;
  }
}
