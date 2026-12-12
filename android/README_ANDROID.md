# Android-only setup

Package ID: `com.pixal.bhaktiverse`

There is intentionally no iOS target/folder in this project.

Run from the project root:

```bash
flutter pub get
flutter run
```

Add Firebase configuration before using Firebase services:
`android/app/google-services.json`

The provided AdMob IDs are Google test IDs. Replace them with your real production AdMob App ID and ad-unit IDs before release.

Configure a real release/upload keystore before publishing the AAB to Google Play.
