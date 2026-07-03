import { Column, Entity, ManyToOne, OneToMany, JoinColumn } from 'typeorm';
import { BaseEntity } from '../../../database/base.entity';
import { VenueEntity } from '../../venues/entities/venue.entity';
import { PoiEntity } from '../../pois/entities/poi.entity';

@Entity('floors')
export class FloorEntity extends BaseEntity {
  @Column({ name: 'venue_id', type: 'uuid' })
  venueId: string;

  @Column({ type: 'smallint' })
  level: number;

  @Column({ type: 'text' })
  name: string;

  @Column({ name: 'name_i18n', type: 'jsonb', default: '{}' })
  nameI18n: Record<string, string>;

  @Column({
    type: 'geometry',
    spatialFeatureType: 'Polygon',
    srid: 4326,
    nullable: true,
  })
  bounds: string | null;

  @Column({ name: 'altitude_m', type: 'numeric', precision: 6, scale: 2, nullable: true })
  altitudeM: number | null;

  @Column({ name: 'floor_plan_url', type: 'text', nullable: true })
  floorPlanUrl: string | null;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;

  @Column({ name: 'sort_order', type: 'smallint', default: 0 })
  sortOrder: number;

  @ManyToOne(() => VenueEntity, (venue) => venue.floors)
  @JoinColumn({ name: 'venue_id' })
  venue: VenueEntity;

  @OneToMany(() => PoiEntity, (poi) => poi.floor)
  pois: PoiEntity[];
}
