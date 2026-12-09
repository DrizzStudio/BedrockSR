# BedrockSR

A Flutter-based Android companion app for Minecraft Bedrock speedrunning.

## Included in this starter release

- Random signed 64-bit seed generator
- Local seed manager (SQLite)
- Speedrun stopwatch with start, pause, resume and reset
- Manual checkpoint splits
- Saved run history and personal best (SQLite)
- Practice category shortcuts
- Local leaderboard based on saved runs
- GitHub Actions workflow to build a release APK

## Important limitations

BedrockSR is currently a **speedrun companion**, not a replacement Minecraft launcher.
Android does not expose a supported public API for arbitrary in-game telemetry. Therefore:
- Splits are manually triggered in this version; automatic game-state detection is not implemented.
- Practice categories are guides/shortcuts only.
- World creation, world backup and world reset are not implemented yet. Safe world access requires Android's Storage Access Framework and explicit folder permission from the user.
- The leaderboard is local to this device. Online rankings require a backend and anti-cheat/verification design.

Seed values are random signed 64-bit integers. A random seed is not guaranteed to be a valid/interesting speedrun seed.

## Build locally

Install Flutter stable and Android Studio's Android SDK, then run:

```bash
flutter doctor
flutter create --platforms=android --org com.bedrocksr --project-name bedrock_sr .
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

## Build with GitHub Actions

1. Create a GitHub repository named `BedrockSR`.
2. Upload/push the contents of this folder to the repository root.
3. Open **Actions** → **BedrockSR Android APK**.
4. Run the workflow, or push a commit to `main`.
5. When the run succeeds, open the workflow run and download the `BedrockSR-Android-APK` artifact.

The workflow generates the Android platform folder using the current Flutter stable SDK, then analyzes, tests and builds the app.

## Project structure

```text
lib/
  main.dart
  models/
    seed_entry.dart
    run_entry.dart
  services/
    app_database.dart
    seed_generator.dart
  screens/
    app_shell.dart
    dashboard_screen.dart
    timer_screen.dart
    seeds_screen.dart
    practice_screen.dart
    leaderboard_screen.dart
test/
  widget_test.dart
.github/workflows/
  android-apk.yml
```

## Versioning

Use tags such as `v1.0.0` for release builds. For a signed Play Store APK/AAB, configure Android signing secrets separately. This workflow currently produces an unsigned release APK suitable for sideload testing.
