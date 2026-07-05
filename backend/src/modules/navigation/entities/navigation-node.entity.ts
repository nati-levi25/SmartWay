import {
  Column,
  CreateDateColumn,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';
import { FloorEntity } from '../../floors/entities/floor.entity';
import { PoiEntity } from '../../pois/entities/poi.entity';

export enum NavNodeType {
  ENTRANCE = 'entrance',
  EXIT = 'exit',
  SHOP = 'shop',
  JUNCTION = 'junction',
  RESTROOM = 'restroom',
  ATM = 'atm',
  ELEVATOR = 'elevator',
  ESCALATOR = 'escalator',
  STAIRS = 'stairs',
}

@Entity('navigation_nodes')
export class NavigationNodeEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'floor_id', type: 'uuid' })
  floorId: string;

  @Column({ name: 'node_type', type: 'enum', enum: NavNodeType, enumName: 'nav_node_type' })
  nodeType: NavNodeType;

  @Column({ name: 'poi_id', type: 'uuid', nullable: true })
  poiId: string | null;

  @Column({ type: 'varchar', length: 255, nullable: true })
  label: string | null;

  @Column({ type: 'double precision' })
  lat: number;

  @Column({ type: 'double precision' })
  lng: number;

  @Column({ name: 'is_origin', type: 'boolean', default: false })
  isOrigin: boolean;

  @Column({ name: 'is_accessible', type: 'boolean', default: true })
  isAccessible: boolean;

  @Column({ type: 'jsonb', default: '{}' })
  metadata: Record<string, unknown>;

  @CreateDateColumn({ type: 'timestamptz', name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ type: 'timestamptz', name: 'updated_at' })
  updatedAt: Date;

  @ManyToOne(() => FloorEntity)
  @JoinColumn({ name: 'floor_id' })
  floor: FloorEntity;

  @ManyToOne(() => PoiEntity, { nullable: true })
  @JoinColumn({ name: 'poi_id' })
  poi: PoiEntity | null;
}
