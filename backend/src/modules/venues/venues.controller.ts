import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { ApiOperation, ApiParam, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { FloorResponseDto } from '../floors/dto/floor-response.dto';
import { VenueResponseDto } from './dto/venue-response.dto';
import { VenuesService } from './venues.service';

@ApiTags('Venues')
@Public()
@Controller('venues')
export class VenuesController {
  constructor(private readonly venuesService: VenuesService) {}

  @ApiOperation({ summary: 'List all active venues' })
  @ApiResponse({ status: 200, description: 'Array of venues', type: [VenueResponseDto] })
  @Get()
  getAll() {
    return this.venuesService.getAll();
  }

  @ApiOperation({ summary: 'Get a venue by ID' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: VenueResponseDto })
  @ApiResponse({ status: 404, description: 'VENUE_NOT_FOUND' })
  @Get(':id')
  getById(@Param('id', ParseUUIDPipe) id: string) {
    return this.venuesService.getById(id);
  }

  @ApiOperation({ summary: 'List floors for a venue' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: [FloorResponseDto] })
  @ApiResponse({ status: 404, description: 'VENUE_NOT_FOUND' })
  @Get(':id/floors')
  getFloors(@Param('id', ParseUUIDPipe) id: string) {
    return this.venuesService.getFloors(id);
  }
}
