# Imperia Sushi

Flutter mobile application for Imperia Sushi in Yerevan.

`develop` is the integration branch. `main` tracks releases.

## Local checks

Use Flutter 3.50.3 stable (bundled Dart 3.14.3). Run from the project root:

```sh
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test testing
flutter analyze --fatal-infos --no-pub
flutter test --no-pub
```

Review each feature locally before merging it into `develop`. Pushing the
reviewed merge to `develop` triggers the same checks in GitHub Actions.
