import { Column, Entity, OneToMany } from 'typeorm';
import { BaseEntity } from '../../../database/base.entity';
import { FloorEntity } from '../../floors/entities/floor.entity';

export enum VenueType {
  MALL = 'mall',
  HOSPITAL = 'hospital',
  UNIVERSITY = 'university',
  AIRPORT = 'airport',
  OTHER = 'other',
}

export interface VenueAddress {
  street: string;
  city: string;
  country: string;
  postalCode?: string;
}

@Entity('venues')
export class VenueEntity extends BaseEntity {
  @Column({ type: 'text' })
  name: string;

  @Column({ type: 'enum', enum: VenueType, enumName: 'venue_type' })
  type: VenueType;

  @Column({ type: 'jsonb' })
  address: VenueAddress;

  @Column({ type: 'text' })
  timezone: string;

  @Column({
    type: 'geometry',
    spatialFeatureType: 'Polygon',
    srid: 4326,
    nullable: true,
  })
  bounds: string | null;

  @Column({ type: 'jsonb', default: '{}' })
  settings: Record<string, unknown>;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;

  @OneToMany(() => FloorEntity, (floor) => floor.venue)
  floors: FloorEntity[];
}
