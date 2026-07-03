import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { FloorsRepository } from './floors.repository';
import { FloorResponseDto } from './dto/floor-response.dto';
import { PoisService } from '../pois/pois.service';
import { PoiResponseDto } from '../pois/dto/poi-response.dto';

@Injectable()
export class FloorsService {
  constructor(
    private readonly floorsRepository: FloorsRepository,
    private readonly poisService: PoisService,
  ) {}

  async getByVenueId(venueId: string): Promise<FloorResponseDto[]> {
    return this.floorsRepository.findByVenueId(venueId);
  }

  async getById(id: string): Promise<FloorResponseDto> {
    const floor = await this.floorsRepository.findById(id);
    if (!floor) {
      throw new HttpException(
        { code: 'FLOOR_NOT_FOUND', message: `Floor "${id}" not found` },
        HttpStatus.NOT_FOUND,
      );
    }
    return floor;
  }

  async getPois(floorId: string): Promise<PoiResponseDto[]> {
    await this.getById(floorId);
    return this.poisService.getByFloorId(floorId);
  }
}
