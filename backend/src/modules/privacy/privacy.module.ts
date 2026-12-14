import { Module } from '@nestjs/common';
import { FaceModule } from '../face/face.module';
import { StaffModule } from '../staff/staff.module';
import { ConsentRecordsModule } from './consent-records';
import { PrivacyController, PublicPrivacyController } from './privacy.controller';
import { PrivacyService } from './privacy.service';

/** The privacy notice, and staff answers to it (DPDP Act 2023). */
@Module({
  imports: [ConsentRecordsModule, FaceModule, StaffModule],
  controllers: [PublicPrivacyController, PrivacyController],
  providers: [PrivacyService],
})
export class PrivacyModule {}
