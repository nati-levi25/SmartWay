import { ApiProperty } from '@nestjs/swagger';

export class NavigationNodeResponseDto {
  @ApiProperty({ example: 'f1b00001-0001-4000-8000-000000000001' })
  id: string;

  @ApiProperty({
    example: 'entrance',
    enum: [
      'entrance',
      'exit',
      'shop',
      'junction',
      'restroom',
      'atm',
      'elevator',
      'escalator',
      'stairs',
    ],
  })
  nodeType: string;

  @ApiProperty({ example: 'e1a00001-0001-4e2a-9b3c-f8d2a5c7e901', nullable: true })
  poiId: string | null;

  @ApiProperty({ example: 'Main Entrance', nullable: true })
  label: string | null;

  @ApiProperty({ example: 32.07338 })
  lat: number;

  @ApiProperty({ example: 34.7921 })
  lng: number;

  @ApiProperty({ example: true })
  isOrigin: boolean;

  @ApiProperty({ example: true })
  isAccessible: boolean;
}
