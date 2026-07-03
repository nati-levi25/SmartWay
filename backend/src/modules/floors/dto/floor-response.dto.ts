import { ApiProperty } from '@nestjs/swagger';

export class FloorResponseDto {
  @ApiProperty({ example: 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012' })
  id: string;

  @ApiProperty({ example: 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901' })
  venueId: string;

  @ApiProperty({ example: 0, description: '0 = ground, negative = basement, positive = upper' })
  level: number;

  @ApiProperty({ example: 'Ground Floor' })
  name: string;

  @ApiProperty({ example: { he: 'קומת קרקע' }, type: 'object' })
  nameI18n: Record<string, string>;

  @ApiProperty({ nullable: true, example: '/static/floor-plans/navismart-demo-mall-ground.svg' })
  floorPlanUrl: string | null;

  @ApiProperty({ example: true })
  isActive: boolean;

  @ApiProperty({ example: 0 })
  sortOrder: number;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  createdAt: string;

  @ApiProperty({ example: '2026-07-02T12:00:00.000Z' })
  updatedAt: string;
}
