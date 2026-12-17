# Nova — Calm productivity, focused work

A local-first Flutter productivity app. No account or remote backend is required.

## Features
- First-launch welcome and display name
- Task create, edit, complete/reopen, delete with undo, search and All/Today/Upcoming/Completed filters
- Priority, category, notes, due date and estimated minutes
- Dashboard progress and weekly focus totals
- Focus timer with 25/5/50 minute presets, pause, resume, reset and session logging
- Activity timeline, weekly focus chart and data-driven suggestions
- Profile work-style preference, system/light/dark theme, haptics/notification preferences
- JSON export to clipboard and local data reset
- Responsive bottom navigation and wide-screen navigation rail

## Architecture
The existing Flutter project structure and Android application identity are retained. The current implementation keeps the local data model/store and feature surfaces in lib/main.dart for a compact, dependency-light first release. Reusable theme and widget foundations remain under lib/core; settings feature entry remains under lib/features/settings. See docs/DESIGN_SYSTEM.md.

SharedPreferences stores a JSON workspace on device. Notification scheduling is not implemented; the preference is stored for a future OS integration.

## Run
```sh
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```
APK: build/app/outputs/flutter-apk/app-release.apk

## Privacy
Tasks, profile preferences, focus totals and activity stay in local app storage. Export copies a JSON backup to the clipboard. Reset permanently clears the local workspace.
