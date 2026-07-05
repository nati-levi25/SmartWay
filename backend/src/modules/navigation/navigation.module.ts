import { Module } from '@nestjs/common';
import { FloorsModule } from '../floors/floors.module';
import { NavigationEdgeRepository } from './navigation-edge.repository';
import { NavigationNodeRepository } from './navigation-node.repository';
import { NavigationController } from './navigation.controller';
import { NavigationService } from './navigation.service';
import { PathfindingService } from './pathfinding.service';

@Module({
  imports: [FloorsModule],
  controllers: [NavigationController],
  providers: [
    NavigationService,
    NavigationNodeRepository,
    NavigationEdgeRepository,
    PathfindingService,
  ],
  exports: [NavigationService],
})
export class NavigationModule {}
