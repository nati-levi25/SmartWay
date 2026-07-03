import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { VenueResponseDto } from './dto/venue-response.dto';

interface VenueRow {
  id: string;
  name: string;
  type: string;
  address: Record<string, unknown>;
  timezone: string;
  bounds: Record<string, unknown> | null;
  settings: Record<string, unknown>;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

const VENUE_SELECT = `
  SELECT
    v.id,
    v.name,
    v.type,
    v.address,
    v.timezone,
    ST_AsGeoJSON(v.bounds)::json AS bounds,
    v.settings,
    v.is_active,
    v.created_at,
    v.updated_at
  FROM venues v
  WHERE v.deleted_at IS NULL
`;

function toDto(row: VenueRow): VenueResponseDto {
  const dto = new VenueResponseDto();
  dto.id = row.id;
  dto.name = row.name;
  dto.type = row.type;
  dto.address = row.address;
  dto.timezone = row.timezone;
  dto.bounds = row.bounds as VenueResponseDto['bounds'];
  dto.settings = row.settings;
  dto.isActive = row.is_active;
  dto.createdAt = row.created_at;
  dto.updatedAt = row.updated_at;
  return dto;
}

@Injectable()
export class VenuesRepository {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  async findAll(): Promise<VenueResponseDto[]> {
    const rows = await this.dataSource.query<VenueRow[]>(
      `${VENUE_SELECT} AND v.is_active = true ORDER BY v.name ASC`,
    );
    return rows.map(toDto);
  }

  async findById(id: string): Promise<VenueResponseDto | null> {
    const rows = await this.dataSource.query<VenueRow[]>(`${VENUE_SELECT} AND v.id = $1`, [id]);
    return rows.length > 0 ? toDto(rows[0]) : null;
  }
}
