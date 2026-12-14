import { Controller, Delete, HttpCode, Param, ParseUUIDPipe } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNoContentResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { AuthUser } from '../../shared/auth/auth-user';
import { CurrentUser, Roles } from '../../shared/auth/decorators';
import { Role } from '../../shared/auth/roles';
import { ProblemDetailsDto } from '../../shared/errors/problem-details.dto';
import { AttendanceService } from './attendance.service';

/** Lives here and not with the other /assignments routes: only attendance knows if a day has begun. */
@ApiTags('rosters')
@ApiBearerAuth()
@ApiUnauthorizedResponse({ type: ProblemDetailsDto })
@Controller('assignments')
export class PlacementsController {
  constructor(private readonly attendance: AttendanceService) {}

  @Delete(':id')
  @HttpCode(204)
  @Roles(Role.ADMIN, Role.WARD_INSPECTOR)
  @ApiOperation({
    summary: "Take someone off a day's plan (today or later, before any attendance)",
    description: 'An inspector can be removed once no workers are placed under them that day.',
  })
  @ApiNoContentResponse()
  @ApiNotFoundResponse({ type: ProblemDetailsDto })
  @ApiConflictResponse({
    type: ProblemDetailsDto,
    description: 'ASSIGNMENT_HAS_ATTENDANCE or ASSIGNMENT_HAS_TEAM',
  })
  remove(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string): Promise<void> {
    return this.attendance.removePlacement(user, id);
  }
}
