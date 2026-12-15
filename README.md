# Keysi Notes

A personal encrypted notes, checklists, private vault, and calendar reminders app (`com.greg.keysi_notes`).

## Release Signing Setup (Android)

Release builds read signing credentials from `android/key.properties` (git-ignored) and fall back to debug signing when the file is absent.

1. Generate an upload keystore (keep it backed up outside the repo):

```bash
keytool -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Copy `android/key.properties.example` to `android/key.properties` and fill in your keystore path, alias, and passwords.

3. Build the release APK or App Bundle:

```bash
flutter build apk --release
flutter build appbundle --release
```

## Versioning

Update `version: <versionName>+<versionCode>` in `pubspec.yaml`. Both the Settings tile and About screen read the real runtime version from package metadata automatically.
