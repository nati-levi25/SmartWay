import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { PoisRepository } from './pois.repository';
import { PoiResponseDto } from './dto/poi-response.dto';

@Injectable()
export class PoisService {
  constructor(private readonly poisRepository: PoisRepository) {}

  async getByFloorId(floorId: string): Promise<PoiResponseDto[]> {
    return this.poisRepository.findByFloorId(floorId);
  }

  async getById(id: string): Promise<PoiResponseDto> {
    const poi = await this.poisRepository.findById(id);
    if (!poi) {
      throw new HttpException(
        { code: 'POI_NOT_FOUND', message: `POI "${id}" not found` },
        HttpStatus.NOT_FOUND,
      );
    }
    return poi;
  }
}
