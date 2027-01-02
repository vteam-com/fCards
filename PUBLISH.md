# Publish / Release Checklist

Use this checklist when preparing a new release.

## 1) Bump the version

Update the `version:` in `pubspec.yaml` (SemVer: `major.minor.patch`).

## 2) Run checks

Run the project checks from the repo root:

```bash
tool/check.sh
```

Notes:
- `tool/check.sh` requires a real Firebase config at `lib/models/app/firebase_options.dart`.
- If you switch Firebase projects, rerun:

```bash
flutterfire configure --out=lib/models/app/firebase_options.dart
```

## 3) Update CHANGELOG

Update `CHANGELOG.md` with a new section for the version and list all notable changes since the previous release.

## 4) Commit

Stage the release changes and commit with the version number:

```bash
git add pubspec.yaml CHANGELOG.md PUBLISH.md
git commit -m "version X.Y.Z"
```

## 5) Push

Push the commit to the remote:

```bash
git push
```

## 6) Beta on TestFlight and Google Play

Pushing to `main` releases the web version only. The phone betas are built on a Mac:

```bash
tool/release_beta.sh ios
tool/release_beta.sh android
```

- The build number is the commit count, so each upload needs a new commit.
- **iOS**: needs Xcode signed in to the team, and the app in App Store Connect (bundle ID `com.vteam.cards.app`). The script uploads the build. The plain `com.vteam.cards` is the Services ID for Apple sign-in on the web: never delete it.
- **Android**: needs Java 21 or later (`flutter config --jdk-dir <path>`); 17 fails in lint. Drop the `.aab` the script names on Play Console > Testing > Internal testing.
- **Android upload key**, once per Mac: create it and point `android/key.properties` at it. Keep a backup of both; neither is in git.

```bash
keytool -genkey -v -keystore ~/cards-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

```properties
storeFile=/Users/<you>/cards-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

- **Google sign-in on Android**: add the SHA-1 of both the upload key and Google's app signing key (Play Console > App integrity) to the Android app in the Firebase console.
