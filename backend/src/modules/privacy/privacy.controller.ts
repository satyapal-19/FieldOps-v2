import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { AuthUser } from '../../shared/auth/auth-user';
import { CurrentUser, Public, Roles } from '../../shared/auth/decorators';
import { Role } from '../../shared/auth/roles';
import {
  AnswerPrivacyNoticeDto,
  ConsentStateDto,
  PrivacyNoticeDto,
  RecordPaperConsentDto,
} from './dto/privacy.dto';
import { PrivacyService } from './privacy.service';

/** The notice is public: staff can read it before signing in, and so can anyone else. */
@ApiTags('public')
@Controller('public/privacy-notice')
export class PublicPrivacyController {
  constructor(private readonly privacy: PrivacyService) {}

  @Public()
  @Get()
  @ApiOperation({ summary: 'The staff privacy notice in every app language' })
  @ApiOkResponse({ type: PrivacyNoticeDto })
  notice(): PrivacyNoticeDto {
    return this.privacy.notice();
  }
}

@ApiTags('privacy')
@ApiBearerAuth()
@Controller('privacy/consents')
export class PrivacyController {
  constructor(private readonly privacy: PrivacyService) {}

  @Get('me')
  @ApiOperation({ summary: 'My current answer to the privacy notice' })
  @ApiOkResponse({ type: ConsentStateDto })
  mine(@CurrentUser() user: AuthUser): Promise<ConsentStateDto> {
    return this.privacy.mine(user);
  }

  @Post('me')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Accept, decline or withdraw; anything but accepting erases my face data',
  })
  @ApiOkResponse({ type: ConsentStateDto })
  answer(
    @CurrentUser() user: AuthUser,
    @Body() dto: AnswerPrivacyNoticeDto,
  ): Promise<ConsentStateDto> {
    return this.privacy.answer(user, dto);
  }

  @Get(':staffId')
  @Roles(Role.ADMIN, Role.WARD_INSPECTOR)
  @ApiOperation({ summary: "A person's current answer (needed before face enrolment)" })
  @ApiOkResponse({ type: ConsentStateDto })
  of(
    @CurrentUser() user: AuthUser,
    @Param('staffId', ParseUUIDPipe) staffId: string,
  ): Promise<ConsentStateDto> {
    return this.privacy.of(user, staffId);
  }

  @Post(':staffId/paper')
  @HttpCode(200)
  @Roles(Role.ADMIN, Role.WARD_INSPECTOR)
  @ApiOperation({ summary: 'Record a signed paper form, for staff without a phone of their own' })
  @ApiOkResponse({ type: ConsentStateDto })
  recordPaper(
    @CurrentUser() user: AuthUser,
    @Param('staffId', ParseUUIDPipe) staffId: string,
    @Body() dto: RecordPaperConsentDto,
  ): Promise<ConsentStateDto> {
    return this.privacy.recordPaper(user, staffId, dto);
  }
}
