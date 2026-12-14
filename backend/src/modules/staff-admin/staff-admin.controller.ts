import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiUnprocessableEntityResponse,
} from '@nestjs/swagger';
import type { AuthUser } from '../../shared/auth/auth-user';
import { CurrentUser, Roles } from '../../shared/auth/decorators';
import { Role } from '../../shared/auth/roles';
import { ProblemDetailsDto } from '../../shared/errors/problem-details.dto';
import { StaffProfileDto } from '../staff/dto/staff-profile.dto';
import {
  CreateStaffDto,
  ImportStaffDto,
  ImportStaffResultDto,
  ListStaffQueryDto,
  MakeInspectorDto,
  RegisteredWorkerDto,
  RegisterWorkerDto,
  StaffPageDto,
  UpdateStaffDto,
} from './dto/staff-admin.dto';
import { StaffAdminService } from './staff-admin.service';

/**
 * HTTP only: maps requests to one service call.
 * Reads: ADMIN (all), WARD_INSPECTOR (own ward), INSPECTOR (own ward's workers).
 * Writes: ADMIN; supervisors register workers under them, ward inspectors also make inspectors.
 */
@ApiTags('staff')
@ApiBearerAuth()
@ApiBadRequestResponse({ type: ProblemDetailsDto, description: 'Validation failed' })
@ApiUnauthorizedResponse({ type: ProblemDetailsDto })
@ApiForbiddenResponse({ type: ProblemDetailsDto })
@Controller('staff')
export class StaffAdminController {
  constructor(private readonly staffAdmin: StaffAdminService) {}

  @Get()
  @Roles(Role.ADMIN, Role.WARD_INSPECTOR, Role.INSPECTOR)
  @ApiOperation({ summary: 'List staff in your scope (paged, by employee code)' })
  @ApiOkResponse({ type: StaffPageDto })
  list(@CurrentUser() user: AuthUser, @Query() query: ListStaffQueryDto): Promise<StaffPageDto> {
    return this.staffAdmin.list(user, query);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get one staff member (yourself, or someone in your scope)' })
  @ApiOkResponse({ type: StaffProfileDto })
  @ApiNotFoundResponse({ type: ProblemDetailsDto })
  get(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseUUIDPipe) id: string,
  ): Promise<StaffProfileDto> {
    return this.staffAdmin.get(user, id);
  }

  @Post()
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create a staff member (ADMIN)' })
  @ApiCreatedResponse({ type: StaffProfileDto })
  @ApiConflictResponse({ type: ProblemDetailsDto, description: 'STAFF_IDENTITY_TAKEN' })
  @ApiUnprocessableEntityResponse({
    type: ProblemDetailsDto,
    description: 'RULE_VIOLATION (role links, reporting line) or AUTH_WEAK_PASSWORD',
  })
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateStaffDto): Promise<StaffProfileDto> {
    return this.staffAdmin.create(user, dto);
  }

  @Post('workers')
  @Roles(Role.WARD_INSPECTOR, Role.INSPECTOR)
  @ApiOperation({
    summary: 'Register a worker under you (ward inspector, inspector); active at once',
    description:
      'The worker joins the standing squad and, when the inspector is already placed today, ' +
      "today's team. Administrators are notified. Check-in also needs an enrolled face.",
  })
  @ApiCreatedResponse({ type: RegisteredWorkerDto })
  @ApiConflictResponse({ type: ProblemDetailsDto, description: 'STAFF_IDENTITY_TAKEN' })
  @ApiUnprocessableEntityResponse({ type: ProblemDetailsDto, description: 'RULE_VIOLATION' })
  registerWorker(
    @CurrentUser() user: AuthUser,
    @Body() dto: RegisterWorkerDto,
  ): Promise<RegisteredWorkerDto> {
    return this.staffAdmin.registerWorker(user, dto);
  }

  @Post(':id/make-inspector')
  @Roles(Role.WARD_INSPECTOR)
  @HttpCode(200)
  @ApiOperation({
    summary: 'Make a worker of your ward an inspector (ward inspector)',
    description:
      'They report to you, leave their squad, lead their own placements from today, and sign in ' +
      'again. Administrators are notified.',
  })
  @ApiOkResponse({ type: StaffProfileDto })
  @ApiNotFoundResponse({ type: ProblemDetailsDto })
  @ApiConflictResponse({ type: ProblemDetailsDto, description: 'VERSION_CONFLICT' })
  @ApiUnprocessableEntityResponse({ type: ProblemDetailsDto, description: 'RULE_VIOLATION' })
  makeInspector(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: MakeInspectorDto,
  ): Promise<StaffProfileDto> {
    return this.staffAdmin.makeInspector(user, id, dto.expectedVersion);
  }

  @Post('import')
  @Roles(Role.ADMIN)
  @HttpCode(200)
  @ApiOperation({
    summary: 'Create staff from a spreadsheet (ADMIN, up to 500 rows per request)',
    description:
      'Codes instead of ids (wardCode, officeCode, reportsToCode). Each row is created on its own ' +
      'with every rule of POST /staff; managers first. Rows already on file come back as EXISTS, ' +
      'so the same file can be sent again after fixing the failed rows.',
  })
  @ApiOkResponse({ type: ImportStaffResultDto })
  importStaff(@CurrentUser() user: AuthUser, @Body() dto: ImportStaffDto): Promise<ImportStaffResultDto> {
    return this.staffAdmin.importStaff(user, dto);
  }

  @Patch(':id')
  @Roles(Role.ADMIN)
  @ApiOperation({
    summary: 'Update or deactivate a staff member (ADMIN, optimistic locking via expectedVersion)',
    description:
      'Changing role, ward, office or phone, or deactivating, signs the person out everywhere.',
  })
  @ApiOkResponse({ type: StaffProfileDto })
  @ApiNotFoundResponse({ type: ProblemDetailsDto })
  @ApiConflictResponse({
    type: ProblemDetailsDto,
    description: 'VERSION_CONFLICT or STAFF_IDENTITY_TAKEN',
  })
  @ApiUnprocessableEntityResponse({ type: ProblemDetailsDto, description: 'RULE_VIOLATION' })
  update(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateStaffDto,
  ): Promise<StaffProfileDto> {
    return this.staffAdmin.update(user, id, dto);
  }
}
