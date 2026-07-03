import { Module } from '@nestjs/common';
import { VenuesController } from './venues.controller';
import { VenuesService } from './venues.service';
import { VenuesRepository } from './venues.repository';
import { FloorsModule } from '../floors/floors.module';

@Module({
  imports: [FloorsModule],
  controllers: [VenuesController],
  providers: [VenuesService, VenuesRepository],
  exports: [VenuesService],
})
export class VenuesModule {}
