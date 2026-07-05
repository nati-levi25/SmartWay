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
import { NavigationNodeEntity } from './navigation-node.entity';

@Entity('navigation_edges')
export class NavigationEdgeEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'floor_id', type: 'uuid' })
  floorId: string;

  @Column({ name: 'from_node_id', type: 'uuid' })
  fromNodeId: string;

  @Column({ name: 'to_node_id', type: 'uuid' })
  toNodeId: string;

  @Column({ name: 'distance_meters', type: 'double precision' })
  distanceMeters: number;

  @Column({ name: 'is_bidirectional', type: 'boolean', default: true })
  isBidirectional: boolean;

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

  @ManyToOne(() => NavigationNodeEntity)
  @JoinColumn({ name: 'from_node_id' })
  fromNode: NavigationNodeEntity;

  @ManyToOne(() => NavigationNodeEntity)
  @JoinColumn({ name: 'to_node_id' })
  toNode: NavigationNodeEntity;
}
