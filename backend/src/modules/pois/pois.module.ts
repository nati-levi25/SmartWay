import { Module } from '@nestjs/common';
import { PoisController } from './pois.controller';
import { PoisService } from './pois.service';
import { PoisRepository } from './pois.repository';

@Module({
  controllers: [PoisController],
  providers: [PoisService, PoisRepository],
  exports: [PoisService],
})
export class PoisModule {}
