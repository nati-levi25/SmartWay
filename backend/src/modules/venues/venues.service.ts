import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { VenuesRepository } from './venues.repository';
import { VenueResponseDto } from './dto/venue-response.dto';
import { FloorsService } from '../floors/floors.service';
import { FloorResponseDto } from '../floors/dto/floor-response.dto';

@Injectable()
export class VenuesService {
  constructor(
    private readonly venuesRepository: VenuesRepository,
    private readonly floorsService: FloorsService,
  ) {}

  async getAll(): Promise<VenueResponseDto[]> {
    return this.venuesRepository.findAll();
  }

  async getById(id: string): Promise<VenueResponseDto> {
    const venue = await this.venuesRepository.findById(id);
    if (!venue) {
      throw new HttpException(
        { code: 'VENUE_NOT_FOUND', message: `Venue "${id}" not found` },
        HttpStatus.NOT_FOUND,
      );
    }
    return venue;
  }

  async getFloors(venueId: string): Promise<FloorResponseDto[]> {
    await this.getById(venueId);
    return this.floorsService.getByVenueId(venueId);
  }
}
