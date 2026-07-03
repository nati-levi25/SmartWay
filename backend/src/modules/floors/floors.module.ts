import { Module } from '@nestjs/common';
import { FloorsController } from './floors.controller';
import { FloorsService } from './floors.service';
import { FloorsRepository } from './floors.repository';
import { PoisModule } from '../pois/pois.module';

@Module({
  imports: [PoisModule],
  controllers: [FloorsController],
  providers: [FloorsService, FloorsRepository],
  exports: [FloorsService],
})
export class FloorsModule {}
