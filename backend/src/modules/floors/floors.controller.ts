import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { ApiOperation, ApiParam, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { PoiResponseDto } from '../pois/dto/poi-response.dto';
import { FloorResponseDto } from './dto/floor-response.dto';
import { FloorsService } from './floors.service';

@ApiTags('Floors')
@Public()
@Controller('floors')
export class FloorsController {
  constructor(private readonly floorsService: FloorsService) {}

  @ApiOperation({ summary: 'Get a floor by ID' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: FloorResponseDto })
  @ApiResponse({ status: 404, description: 'FLOOR_NOT_FOUND' })
  @Get(':id')
  getById(@Param('id', ParseUUIDPipe) id: string) {
    return this.floorsService.getById(id);
  }

  @ApiOperation({ summary: 'List POIs on a floor' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: [PoiResponseDto] })
  @ApiResponse({ status: 404, description: 'FLOOR_NOT_FOUND' })
  @Get(':id/pois')
  getPois(@Param('id', ParseUUIDPipe) id: string) {
    return this.floorsService.getPois(id);
  }
}
