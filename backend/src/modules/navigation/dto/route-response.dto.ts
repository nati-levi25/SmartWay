import { ApiProperty } from '@nestjs/swagger';

export class RouteWaypointDto {
  @ApiProperty({ example: 32.07338 })
  lat: number;

  @ApiProperty({ example: 34.7921 })
  lng: number;
}

export class RouteResponseDto {
  @ApiProperty({ example: 'f1b00001-0001-4000-8000-000000000001' })
  fromNodeId: string;

  @ApiProperty({ example: 'f1b00006-0006-4000-8000-000000000006' })
  toNodeId: string;

  @ApiProperty({ example: 96.3 })
  distanceMeters: number;

  @ApiProperty({ type: [RouteWaypointDto] })
  path: RouteWaypointDto[];
}
