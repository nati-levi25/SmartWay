import { ApiProperty } from '@nestjs/swagger';

export interface GeoJsonPoint {
  type: 'Point';
  coordinates: [number, number];
}

export class PoiResponseDto {
  @ApiProperty({ example: 'uuid-...' })
  id: string;

  @ApiProperty({ example: 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901' })
  venueId: string;

  @ApiProperty({ example: 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012' })
  floorId: string;

  @ApiProperty({ example: 'Starbucks' })
  name: string;

  @ApiProperty({ example: {}, type: 'object' })
  nameI18n: Record<string, string>;

  @ApiProperty({
    example: 'food',
    enum: [
      'store',
      'restroom',
      'elevator',
      'stair',
      'exit',
      'entrance',
      'info',
      'parking',
      'food',
      'medical',
      'atm',
      'prayer_room',
      'other',
    ],
  })
  category: string;

  @ApiProperty({ type: 'object', example: { type: 'Point', coordinates: [34.79132, 32.07401] } })
  location: GeoJsonPoint;

  @ApiProperty({ type: 'object' })
  metadata: Record<string, unknown>;

  @ApiProperty({ example: true })
  isSearchable: boolean;

  @ApiProperty({ example: false })
  isPromoted: boolean;

  @ApiProperty({ example: 5 })
  sortOrder: number;

  @ApiProperty({ example: 'f1b00001-0001-4000-8000-000000000001', nullable: true })
  navigationNodeId: string | null;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  createdAt: string;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  updatedAt: string;
}
