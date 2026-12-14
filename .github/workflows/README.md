# Jashu's Little World — corrected GitHub build package

This project is the actual preschool Flutter app, not Flutter's starter counter app.

## Repository layout
- `pubspec.yaml` at the repository root
- `lib/main.dart` at the repository root's `lib/` directory
- `test/widget_test.dart` in `test/`
- `.github/workflows/android-apk.yml` is the ONLY YAML file inside `.github/workflows/`

## Important cleanup BEFORE upload
Delete the misplaced `.github/workflows/pubspec.yaml` and any other wrongly placed files. Delete obsolete `.github/workflows/build-apk.yml` to avoid duplicate builds. Delete any root-level `widget_test.dart` and old template `test/widget_test.dart` (replace with the included one). Replace the existing `lib/main.dart` with this package's `lib/main.dart`.

Upload all included files preserving directory structure. In GitHub Actions, select **Build Jashu Android APK**, then **Run workflow**. After successful build, download the artifact ZIP and extract `app-release.apk`.

## Scope and caveats
The app has parent-managed YouTube IDs, a vertical video feed, drawing, original rhymes read by device text-to-speech, a small learning quiz and a break reminder. Video playback requires internet and may show YouTube UI/ads/external navigation; parents should supervise. TTS languages depend on installed Android voice packs. The adult math gate is a basic deterrent, not strong authentication. The release APK uses Flutter's default debug signing for personal testing, NOT Play Store distribution. No APK has been compiled or tested in this environment; GitHub Actions will report actual build/test results.
