import { ApiProperty } from '@nestjs/swagger';

export interface GeoJsonPolygon {
  type: 'Polygon';
  coordinates: number[][][];
}

export class VenueResponseDto {
  @ApiProperty({ example: 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901' })
  id: string;

  @ApiProperty({ example: 'NaviSmart Demo Mall' })
  name: string;

  @ApiProperty({ example: 'mall', enum: ['mall', 'hospital', 'university', 'airport', 'other'] })
  type: string;

  @ApiProperty({
    example: {
      street: '5 Rothschild Blvd',
      city: 'Tel Aviv',
      country: 'IL',
      postalCode: '6688227',
    },
  })
  address: Record<string, unknown>;

  @ApiProperty({ example: 'Asia/Jerusalem' })
  timezone: string;

  @ApiProperty({ nullable: true, type: 'object' })
  bounds: GeoJsonPolygon | null;

  @ApiProperty({ type: 'object' })
  settings: Record<string, unknown>;

  @ApiProperty({ example: true })
  isActive: boolean;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  createdAt: string;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  updatedAt: string;
}
