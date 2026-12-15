# MVP-0.1 Alpha Test Checklist

## A. Account
- [ ] Create account (signup flow)
- [ ] Login with credentials
- [ ] Logout and re-login (session persistence)
- [ ] Verify welcome page loads after logout

## B. Onboarding
- [ ] Complete onboarding flow (profile setup)
- [ ] Persist profile data (firstName, lastName, email)
- [ ] Re-open app and verify saved data restored
- [ ] Verify session restoration after restart

## C. Home
- [ ] View progress overview
- [ ] View goals list
- [ ] View recommendations
- [ ] Verify home screen renders correctly

## D. Activity & Runtime
- [ ] Select an activity from the list
- [ ] Start a new session (POST /activity-session)
- [ ] Record audio (WAV file generated)
- [ ] Navigate to /runtime/:sessionId
- [ ] Verify recording is stored and accessible
- [ ] Transcribe audio (POST /speech/transcribe)
- [ ] Review transcription results
- [ ] Complete assessment cycle (Assessment → Summary → Feedback → Recommendation)

## E. Assessment / Summary / Feedback / Recommendation
- [ ] Complete full assessment cycle end-to-end
- [ ] Verify feedback is displayed correctly
- [ ] Verify recommendation is presented
- [ ] Verify recommendation links to appropriate activities

## F. Profile & Settings
- [ ] Edit profile (name, preferences)
- [ ] Save profile changes
- [ ] Verify settings persist across app restarts
- [ ] Update timezone, theme, notification preferences
- [ ] Verify microphone/speaker toggles work

## G. Progress / Goals / Achievements
- [ ] View progress bar
- [ ] View goals and achievements
- [ ] Verify achievement unlocking works
- [ ] Verify goal progression tracking

## Lifecycle & Reopening
- [ ] Login → Close app → Reopen → Verify session intact
- [ ] Login → Force close → Reopen → Verify session intact
- [ ] Login → Crash app → Restart → Verify recovery
- [ ] Navigation between screens preserves state

## Persistence Verification
- [ ] First-time user flows complete without manual intervention
- [ ] Data survives app restart
- [ ] Database writes are committed correctly
- [ ] No data loss during transitions

## Regression Checks (Post-Code Changes)
- [ ] Backend CI: `npm run test:gold-path:ci` → 16/16 PASS
- [ ] Mobile static analysis: `flutter analyze --no-fatal-infos` → 0 issues
- [ ] Mobile tests: `flutter test` → 31/31 PASS
- [ ] Web build: `flutter build web` → Successful

## Sign-off
- [ ] All critical paths tested
- [ ] No blocking defects remain
- [ ] No new technical debt introduced
- [ ] Documentation updated

**Status:** ➜️ To be marked PASS after verification