export class ProfileResponse {
  userId: string;
  firstName?: string;
  lastName?: string;
  avatarUrl?: string;
  avatarBackgroundColor?: string;
  language: string;
  nativeLanguage?: string;
  nativeVariant?: string;
  targetLanguage?: string;
  targetVariant?: string;
  goal?: string;
  dailyMinutes?: number;
  proficiencyLevel?: string;
  interests: (string | null)[];
  onboardingCompleted: boolean;
  currentCourseId?: string;
  timeZone: string | null;
  createdAt: Date;
  updatedAt: Date;

  constructor(profile: {
    userId: string;
    firstName: string | null;
    lastName: string | null;
    avatarUrl: string | null;
    avatarBackgroundColor: string | null;
    language: string;
    nativeLanguage: string | null;
    nativeVariant: string | null;
    targetLanguage: string | null;
    targetVariant: string | null;
    goal: string | null;
    dailyMinutes: number | null;
    proficiencyLevel: string | null;
    interests: unknown;
    onboardingCompleted: boolean;
    currentCourseId: string | null;
    timeZone: string | null;
    createdAt: Date;
    updatedAt: Date;
  }) {
    this.userId = profile.userId;

    this.firstName = profile.firstName ?? undefined;
    this.lastName = profile.lastName ?? undefined;

    this.avatarUrl = profile.avatarUrl ?? undefined;
    this.avatarBackgroundColor = profile.avatarBackgroundColor ?? undefined;

    this.language = profile.language;
    this.nativeLanguage = profile.nativeLanguage ?? undefined;
    this.nativeVariant = profile.nativeVariant ?? undefined;
    this.targetLanguage = profile.targetLanguage ?? undefined;
    this.targetVariant = profile.targetVariant ?? undefined;
    this.goal = profile.goal ?? undefined;
    this.dailyMinutes = profile.dailyMinutes ?? undefined;
    this.proficiencyLevel = profile.proficiencyLevel ?? undefined;
    this.interests = Array.isArray(profile.interests) ? profile.interests : [];
    this.onboardingCompleted = profile.onboardingCompleted;

    this.currentCourseId = profile.currentCourseId ?? undefined;

    this.timeZone = profile.timeZone;

    this.createdAt = profile.createdAt;
    this.updatedAt = profile.updatedAt;
  }
}

