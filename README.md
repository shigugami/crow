# CROW — Flutter application foundation

This is the first cross-platform CROW application foundation. It is a Flutter project intended for Android, iOS, Windows, macOS, Linux and web targets supported by Flutter.

## Included
- CROW black-and-white visual direction with system/light/dark appearance settings
- Main navigation: Home, Discover, Chats, CROW AI, Settings
- Local post creation and a sample social feed
- Basic local feed interactions
- CROW AI chat interface placeholder

## Important: not a production social network yet
Authentication, cloud database, real-time messaging, media upload, push notifications, AI model access, end-to-end encryption, moderation services, payments, voice/video calls and production anti-scam detection still require backend services and security engineering. The CROW AI screen is currently an interface placeholder; it does not call an AI model.

## Build an Android APK

### Option A: on a computer
Install Flutter and Android Studio, then open this project folder in a terminal and run:

```bash
flutter create --platforms=android --project-name crow .
flutter pub get
flutter build apk --release
```

The APK is normally created at:

`build/app/outputs/flutter-apk/app-release.apk`

### Option B: using a phone and GitHub Actions
This project includes `.github/workflows/build-apk.yml` for a cloud build.

1. Sign in to GitHub in your browser.
2. Create a new repository named `crow`.
3. Upload the contents of this project folder to the repository (the `.github/workflows/build-apk.yml` file must be included).
4. Open the repository's **Actions** tab.
5. Select **Build CROW Android APK**.
6. Tap **Run workflow** if it has not started automatically.
7. Wait for the workflow to finish successfully.
8. Open the completed workflow run, find **Artifacts**, and download `crow-android-apk`.
9. Extract that downloaded artifact ZIP. It contains `app-release.apk`.
10. Open the APK on your Android phone and follow Android's installation prompts.

The GitHub cloud build generates the Android project files, compiles the app and uploads the APK as an artifact. GitHub account and Actions availability/usage limits apply. Do not add passwords, API keys or signing secrets to the repository.

## Project structure
- `lib/main.dart` — current app shell and initial screens
- `pubspec.yaml` — Flutter project manifest
- `.github/workflows/build-apk.yml` — cloud Android APK build workflow

## Next development sequence
1. Connect secure account registration (email and international phone verification).
2. Add backend API, database and user profiles.
3. Implement real-time chat, media storage and push notifications.
4. Integrate CROW AI through a secured server-side API (never embed provider secrets in the app).
5. Build moderation and anti-scam services with evidence handling, rate limits, human review and appeals.
6. Add calls, communities, creator features and monetisation.
7. Perform security, privacy, accessibility and device testing before release.
