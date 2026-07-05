import {
  Controller,
  Get,
  HttpException,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Query,
} from '@nestjs/common';
import { ApiOperation, ApiParam, ApiQuery, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { NavigationNodeResponseDto } from './dto/navigation-node-response.dto';
import { RouteResponseDto } from './dto/route-response.dto';
import { NavigationService } from './navigation.service';

@ApiTags('Navigation')
@Public()
@Controller('floors')
export class NavigationController {
  constructor(private readonly navigationService: NavigationService) {}

  @ApiOperation({ summary: 'List selectable origin nodes for a floor' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: [NavigationNodeResponseDto] })
  @ApiResponse({ status: 404, description: 'FLOOR_NOT_FOUND' })
  @Get(':id/origin-nodes')
  getOriginNodes(@Param('id', ParseUUIDPipe) id: string) {
    return this.navigationService.getOriginNodes(id);
  }

  @ApiOperation({ summary: 'Compute a route between two navigation nodes on a floor' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiQuery({
    name: 'fromNodeId',
    type: 'string',
    description: 'UUID of the origin navigation node',
  })
  @ApiQuery({
    name: 'toNodeId',
    type: 'string',
    description: 'UUID of the destination navigation node',
  })
  @ApiResponse({ status: 200, type: RouteResponseDto })
  @ApiResponse({ status: 400, description: 'ROUTE_SAME_ORIGIN_DESTINATION | VALIDATION_ERROR' })
  @ApiResponse({ status: 404, description: 'FLOOR_NOT_FOUND | NODE_NOT_FOUND | ROUTE_NOT_FOUND' })
  @Get(':id/route')
  async getRoute(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('fromNodeId') fromNodeId: string | undefined,
    @Query('toNodeId') toNodeId: string | undefined,
  ) {
    if (!fromNodeId || !toNodeId) {
      throw new HttpException(
        { code: 'VALIDATION_ERROR', message: 'fromNodeId and toNodeId query params are required' },
        HttpStatus.BAD_REQUEST,
      );
    }
    return this.navigationService.getRoute(id, fromNodeId, toNodeId);
  }
}
