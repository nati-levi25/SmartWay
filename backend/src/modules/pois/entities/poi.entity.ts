import { Column, Entity, ManyToOne, JoinColumn } from 'typeorm';
import { BaseEntity } from '../../../database/base.entity';
import { FloorEntity } from '../../floors/entities/floor.entity';
import { VenueEntity } from '../../venues/entities/venue.entity';

export enum PoiCategory {
  STORE = 'store',
  RESTROOM = 'restroom',
  ELEVATOR = 'elevator',
  STAIR = 'stair',
  EXIT = 'exit',
  ENTRANCE = 'entrance',
  INFO = 'info',
  PARKING = 'parking',
  FOOD = 'food',
  MEDICAL = 'medical',
  ATM = 'atm',
  PRAYER_ROOM = 'prayer_room',
  OTHER = 'other',
}

@Entity('pois')
export class PoiEntity extends BaseEntity {
  @Column({ name: 'venue_id', type: 'uuid' })
  venueId: string;

  @Column({ name: 'floor_id', type: 'uuid' })
  floorId: string;

  @Column({ type: 'text' })
  name: string;

  @Column({ name: 'name_i18n', type: 'jsonb', default: '{}' })
  nameI18n: Record<string, string>;

  @Column({ type: 'enum', enum: PoiCategory, enumName: 'poi_category' })
  category: PoiCategory;

  @Column({ type: 'geometry', spatialFeatureType: 'Point', srid: 4326 })
  location: string;

  @Column({
    type: 'geometry',
    spatialFeatureType: 'Polygon',
    srid: 4326,
    nullable: true,
  })
  polygon: string | null;

  @Column({ type: 'jsonb', default: '{}' })
  metadata: Record<string, unknown>;

  @Column({ name: 'is_searchable', type: 'boolean', default: true })
  isSearchable: boolean;

  @Column({ name: 'is_promoted', type: 'boolean', default: false })
  isPromoted: boolean;

  @Column({ name: 'sort_order', type: 'int', default: 0 })
  sortOrder: number;

  @ManyToOne(() => VenueEntity)
  @JoinColumn({ name: 'venue_id' })
  venue: VenueEntity;

  @ManyToOne(() => FloorEntity, (floor) => floor.pois)
  @JoinColumn({ name: 'floor_id' })
  floor: FloorEntity;
}
