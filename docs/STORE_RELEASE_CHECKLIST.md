# NaviSmart — App Store Release Checklist

**Version:** 1.0
**Date:** 2026-07-02

Use this checklist for every app release submitted to Apple App Store and Google Play Store. Complete it in order — do not skip steps. Each item must be checked by the engineer and confirmed by QA Lead before submission.

---

## Pre-Submission Preparation

### Version and Build Numbers

- [ ] `pubspec.yaml` `version` field updated to the correct `MAJOR.MINOR.PATCH+BUILD_NUMBER`
- [ ] Build number is strictly incremented over the previous submission (never reuse a build number)
- [ ] Version in `pubspec.yaml` matches the version in `backend/package.json` (they should be in sync for release tracking)
- [ ] `CHANGELOG.md` entry written for this version
- [ ] Release notes written for both stores (see store-specific sections below)

### Code Quality Gate

- [ ] All unit and integration tests pass on `main` branch
- [ ] `flutter analyze` — zero errors, zero warnings
- [ ] `dart format --set-exit-if-changed .` — no formatting issues
- [ ] No `debugPrint` statements in release build (enforced by lint rule)
- [ ] No hardcoded staging URLs or test credentials in the codebase
- [ ] Sentry DSN configured for production environment (not staging)
- [ ] Certificate pinning enabled and verified against production API hostname

### Security Verification

- [ ] JWT tokens stored in `flutter_secure_storage` — verified by reviewing `auth_repository.dart`
- [ ] No API keys, secrets, or PII in the source code (run `git grep -i "api_key\|secret\|password" lib/`)
- [ ] Release build uses obfuscation: `--obfuscate --split-debug-info=build/symbols/`
- [ ] Debug symbols uploaded to Sentry for the release build
- [ ] Deep link whitelist reviewed — no unexpected hosts in `AppLinks` configuration

### Device and OS Testing

- [ ] Tested on iOS: minimum supported version (iOS 15)
- [ ] Tested on iOS: latest stable iOS (iOS 18.x)
- [ ] Tested on Android: minimum SDK (API 26 / Android 8.0)
- [ ] Tested on Android: latest stable Android (Android 15)
- [ ] Tested on a low-end device (2GB RAM) — verify app cold start < 3 seconds
- [ ] Tested in RTL mode (Arabic locale) — verify no layout breakage
- [ ] Tested offline — verify map renders and routing works from cache
- [ ] Tested with VoiceOver (iOS) — verify navigation instructions are read aloud
- [ ] Tested with TalkBack (Android) — verify all UI elements have correct content descriptions

### Core Flow Verification (Staging → Production)

- [ ] App launch → venue detection → correct venue shown
- [ ] Search: search for a POI → result appears → route computed correctly
- [ ] Navigation: full route followed — all step instructions correct and readable
- [ ] Multi-floor navigation: route crossing 2+ floors — floor change instruction fires correctly
- [ ] Accessibility mode: activate → route uses elevator only → confirmed
- [ ] BLE positioning: beacon scanned → position dot updates on map
- [ ] Offline: disable network → map still renders → route still computes
- [ ] Push notification: trigger a location-based notification on a test device → received within 10 seconds
- [ ] Account: register → login → logout → login again → session restored
- [ ] Account deletion: delete account → confirm PII removed within expected window

---

## iOS App Store

### Build Preparation

- [ ] Flutter release build: `flutter build ios --release --obfuscate --split-debug-info=build/symbols/ios/`
- [ ] Archive opened in Xcode: `open ios/Runner.xcworkspace`
- [ ] Correct team and signing certificate selected in Xcode → Product → Archive
- [ ] Archive validated in Xcode Organizer — no validation errors
- [ ] Archive uploaded to App Store Connect from Xcode Organizer

### App Store Connect Configuration

- [ ] App version number matches `pubspec.yaml`
- [ ] Build selected for this submission is the correct archive (verify by build number)
- [ ] Release notes written for all supported languages (English, Arabic, Hebrew)
  - English: max 4,000 characters
  - Arabic: verified for RTL correctness by native speaker or translator
  - Hebrew: verified for RTL correctness
- [ ] "What's New" text does not reference internal jira/ticket IDs
- [ ] Age rating reviewed — confirm no changes to content that would alter the rating

### Privacy and Compliance

- [ ] Privacy Nutrition Label reviewed in App Store Connect:
  - [ ] Location data: "Precise location" → "App Functionality" → "Not linked to user" (if anonymous mode)
  - [ ] Contact info (email): "Email address" → "Account Management" → "Linked to user"
  - [ ] Usage data (navigation sessions): "Product Interaction" → "Analytics" → "Linked to user"
  - [ ] Crash data: "Crash Data" → "App Functionality" → "Not linked to user"
- [ ] Privacy Policy URL live and accessible: `https://navismart.app/privacy`
- [ ] Privacy Policy updated to reflect any new data collected in this release
- [ ] `PrivacyInfo.xcprivacy` manifest file present and lists all required reason API usage
- [ ] Export Compliance: app does NOT include encryption beyond standard iOS system encryption → "No" for export compliance

### Permissions (Info.plist)

Verify all used permission strings are present and clearly explain why the permission is needed:

- [ ] `NSBluetoothAlwaysUsageDescription` — "NaviSmart uses Bluetooth to detect your indoor position using nearby beacons."
- [ ] `NSLocationWhenInUseUsageDescription` — "NaviSmart uses your location to show your position on the venue map and provide turn-by-turn directions."
- [ ] `NSLocationAlwaysAndWhenInUseUsageDescription` — only present if background location is requested (asset tracking venues only)
- [ ] `NSUserNotificationsUsageDescription` (if using local notifications for arrival)

### App Review Notes

- [ ] Demo account credentials included in App Review notes (if reviewer needs to log in)
- [ ] Explanation provided for any non-obvious functionality (e.g., why Bluetooth is needed)
- [ ] Venue test environment or test venue specified in notes if reviewer needs to test navigation

### TestFlight (Pre-Review)

- [ ] Internal testing group has tested the build for at least 24 hours with no P0/P1 issues
- [ ] External TestFlight beta testers (venue stakeholders) have approved this build
- [ ] All TestFlight feedback addressed or documented as known issues

---

## Google Play Store

### Build Preparation

- [ ] Flutter release build: `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/android/`
- [ ] AAB signed with the upload keystore (managed by Codemagic or local Fastlane)
- [ ] AAB verified: `bundletool validate --bundle=build/app/outputs/bundle/release/app-release.aab`
- [ ] APK test set generated and tested on physical device: `bundletool build-apks ...`

### Play Console Configuration

- [ ] App version name and version code match `pubspec.yaml`
- [ ] Release notes written in all supported languages (English, Arabic, Hebrew)
  - Play Store: max 500 characters per language
- [ ] Release track: Internal → Closed Testing → Production (staged rollout)

### Privacy and Compliance

- [ ] Data Safety section reviewed and updated in Play Console:
  - [ ] Location: Precise location → "Navigation and wayfinding" → Optional (user choice) → Not shared with third parties
  - [ ] Personal info (email): Account management → User-initiated deletion supported
  - [ ] App activity (navigation sessions): "App interactions" → Analytics → Not shared
  - [ ] Crash logs: App functionality → Not shared
- [ ] Privacy Policy URL live and accessible (same URL as iOS)
- [ ] "Is this app designed primarily for children?" — confirmed: No
- [ ] Content rating questionnaire completed — confirm rating has not changed
- [ ] Target audience confirmed (not directed at children under 13)

### Permissions (AndroidManifest.xml)

- [ ] `BLUETOOTH_SCAN` — present; `android:usesPermissionFlags="neverForLocation"` set
- [ ] `ACCESS_FINE_LOCATION` — present; usage description in the app's permission dialog
- [ ] `ACCESS_BACKGROUND_LOCATION` — only present if background location is needed; rationale displayed before requesting
- [ ] `FOREGROUND_SERVICE` — present if navigation foreground service is used
- [ ] `POST_NOTIFICATIONS` — present for Android 13+; runtime request implemented

### Staged Rollout Plan

- [ ] Initial rollout: 10% of users
- [ ] 24 hours at 10%: monitor Android Vitals for crash rate < 0.5%
- [ ] Expand to 50% after 24 hours if crash rate is clean
- [ ] Expand to 100% after 48 hours if stable
- [ ] If crash rate exceeds 1% at any stage: halt rollout immediately

---

## Post-Submission Monitoring

### Immediately After Submission

- [ ] Sentry release created: `sentry-cli releases new <version>`
- [ ] Sentry release finalized with deploy info
- [ ] Debug symbols uploaded to Sentry for symbolication

### During App Review (iOS: typically 1–3 days)

- [ ] Monitor App Store Connect for review status
- [ ] On rejection: read rejection reason carefully, fix the specific issue, resubmit
- [ ] Common iOS rejection reasons: incomplete privacy manifest, Bluetooth permission explanation too vague, missing demo account

### First 72 Hours After Release

- [ ] Monitor Sentry for new crash types introduced in this version
- [ ] Check Android Vitals crash rate in Play Console
- [ ] Check App Store crash reports in Xcode Organizer (available 24h after release)
- [ ] Monitor user reviews for new negative feedback patterns
- [ ] Monitor backend error rate for any client-side issues that surface as API errors

### Sign-Off

| Role        | Name | Sign-Off Date |
|-------------|------|---------------|
| QA Lead     |      |               |
| Flutter Lead|      |               |
| CTO         |      |               |
