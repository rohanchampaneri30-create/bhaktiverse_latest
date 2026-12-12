# Firebase Setup — BhaktiVerse

Package ID:
`com.pixal.bhaktiverse`

Platform:
Android only.

## 1. Create Firebase Android app

In Firebase Console, create/add an Android app with:

`com.pixal.bhaktiverse`

Download `google-services.json` and place it at:

`android/app/google-services.json`

## 2. Generate FlutterFire configuration (recommended)

Run:

```bash
flutterfire configure
```

Select the same Firebase project and Android app. This generates `lib/firebase_options.dart`.

Then update `lib/main.dart` to initialize Firebase with `DefaultFirebaseOptions.currentPlatform`.

## 3. Authentication

Enable the sign-in providers you intend to use in Firebase Authentication.

## 4. Firestore

Create these collections as needed:

- `users`
- `gita_chapters`
- `gita_verses`
- `bhajans`
- `meditation`
- `quizzes`
- `quotes`
- `daily_verse`
- `banners`
- `app_config`

## 5. Storage

Suggested folders:

- `gita/audio/`
- `bhajans/audio/`
- `bhajans/images/`
- `meditation/audio/`
- `meditation/images/`
- `quotes/`
- `banners/`

## 6. Notifications

FCM is included. After Firebase is configured, the app requests Android notification permission and obtains an FCM token.

## 7. Security

Before production, create Firestore and Storage security rules that only allow the intended reads/writes. Do not use open `allow read, write: if true` rules in production.
