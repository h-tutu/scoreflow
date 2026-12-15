# ScoreFlow app (M0)

Flutter app for iOS / Android / Windows / macOS. The pure Dart core lives in
`../packages/scoreflow_core`.

## Toolchain

From the repository root:

```sh
./tool/bootstrap-flutter.sh   # once, downloads Flutter 3.50.3 into .tooling/
./tool/dev.sh flutter --version
```

All Flutter/Dart commands should run through `./tool/dev.sh` so `HOME`,
`PUB_CACHE` and the China mirrors are set consistently.

## Run checks

```sh
./tool/check.sh
```

## Run

From this `app/` directory:

```sh
../tool/dev.sh flutter pub get
../tool/dev.sh flutter run -d <device-id>
```

Current M0 screens:

- home shell: status + entry points
- **20 页基准**: synthetic 20-page virtual strip, FPS/RSS/progress overlay
- **导入管线**: pick images, decode/hash/store/thumbs

## Android build

From this `app/` directory:

```sh
../tool/dev.sh flutter build apk --profile --target-platform android-arm64
# output: build/app/outputs/flutter-apk/app-profile.apk
```

A local profile APK (about 36.7 MB, includes the MIDI spike and benchmark report) is copied to
`dist/scoreflow-m0-profile-arm64.apk` for sideloading. It has not been run on a
device from this Linux host yet.

## Regenerate app screenshots

From this `app/` directory:

```sh
../tool/dev.sh flutter test tool/app_screens_test.dart
# writes ../docs/screenshots/m0/*.png
```

## M0 device runs

See `../docs/11-m0-runbook.md` for Android/Windows measurement steps and the
record table.

## Package identity

- display name: 谱流 (Android/iOS), ScoreFlow (desktop)
- temporary bundle id: `com.scoreflow.app`
- final bundle id must be confirmed before signing.
