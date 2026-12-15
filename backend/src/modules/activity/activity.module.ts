import { Module } from '@nestjs/common';
import { ActivityController } from './controllers/activity.controller';
import { ActivitySessionController } from './controllers/activity-session.controller';
import { RuntimeAssessmentController } from './controllers/assessment.controller';
import { SummaryController } from './controllers/summary.controller';
import { ImmersionController } from './controllers/immersion.controller';
import { RecommendationController } from './controllers/recommendation.controller';
import { ProgressController } from './controllers/progress.controller';
import { GoalsController } from './controllers/goals.controller';
import { AchievementsController } from './controllers/achievements.controller';
import { ActivityService } from './services/activity.service';
import { ActivitySessionService } from './services/activity-session.service';
import { RuntimeAssessmentService } from './services/assessment.service';
import { RecommendationService } from './services/recommendation.service';
import { ImmersionService } from './services/immersion.service';
import { TtsService } from './services/tts.service';
import { StreakService } from './services/streak.service';
import { TimeMetricsService } from './services/time-metrics.service';
import { ActivityRepository } from './repositories/activity.repository';
import { ActivitySessionRepository } from './repositories/activity-session.repository';
import { LearningModule } from '../learning/learning.module';

@Module({
imports: [LearningModule],
  controllers: [ActivityController, ActivitySessionController, RuntimeAssessmentController, SummaryController, ImmersionController, RecommendationController, ProgressController, GoalsController, AchievementsController],
  providers: [
    ActivityService,
    ActivitySessionService,
    RuntimeAssessmentService,
    RecommendationService,
    ImmersionService,
    TtsService,
    StreakService,
    TimeMetricsService,
    ActivityRepository,
    ActivitySessionRepository,
  ],
  exports: [ActivityService, ActivitySessionService, RuntimeAssessmentService, RecommendationService, StreakService, TimeMetricsService, ActivityRepository],
})
export class ActivityModule {}
