import { Controller, Get, Param, Request, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { ActivityService } from '../services/activity.service';

@Controller('activities')
@UseGuards(JwtAuthGuard)
export class ActivityController {
  constructor(private readonly activityService: ActivityService) {}

  @Get()
  getCatalog(@Request() req: AuthenticatedRequest) {
    return this.activityService.getCatalog(req.user.id);
  }

  @Get(':id')
  getActivity(@Param('id') id: string) {
    return this.activityService.getActivity(id);
  }
}
