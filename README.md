# EasyTask — Users App (Flutter)

Mobile app for the EasyTask multi-organization task platform (Android; package
`com.easytask.users`). Talks to the Spring Boot backend at `/api/v1`.

## Run (dev, phone over USB)

```bash
export PATH="$HOME/development/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"
adb reverse tcp:8080 tcp:8080   # phone -> PC backend tunnel; re-run after replug
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api/v1
```

If `flutter run` install fails (MIUI `INSTALL_FAILED_USER_RESTRICTED`), build and
install directly:

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Push notifications (FCM)

- Requires `android/app/google-services.json` (gitignored — get it from the
  Firebase console, project `easytask-9f54c`, Android app `com.easytask.users`).
- The backend must run with `FIREBASE_CREDENTIALS` set, otherwise no pushes are sent.
- Push delivery goes phone ← Google ← backend over the internet; the `adb reverse`
  tunnel is only for the REST API.
- Token lifecycle: registered on login/bootstrap (`POST /me/devices`), unregistered
  on logout. Foreground messages show heads-up notifications; tapping a
  notification (any app state) opens the task.

## Verify

```bash
flutter analyze
flutter test
flutter build apk --debug
```
