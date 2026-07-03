import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { ApiOperation, ApiParam, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { PoiResponseDto } from './dto/poi-response.dto';
import { PoisService } from './pois.service';

@ApiTags('POIs')
@Public()
@Controller('pois')
export class PoisController {
  constructor(private readonly poisService: PoisService) {}

  @ApiOperation({ summary: 'Get a POI by ID' })
  @ApiParam({ name: 'id', type: 'string', format: 'uuid' })
  @ApiResponse({ status: 200, type: PoiResponseDto })
  @ApiResponse({ status: 404, description: 'POI_NOT_FOUND' })
  @Get(':id')
  getById(@Param('id', ParseUUIDPipe) id: string) {
    return this.poisService.getById(id);
  }
}
