# Google Play Store checklist

## Identity

- App name: **BhaktiVerse**
- Android application ID: **com.pixal.bhaktiverse**
- Version: `1.0.0+1`
- Android only; no iOS configuration is included.

## Before release

1. Add `android/app/google-services.json` from the Firebase project for `com.pixal.bhaktiverse`.
2. Run `flutterfire configure` and wire the generated `firebase_options.dart` into `main.dart`.
3. Replace the AdMob test App ID and test ad unit IDs with your production IDs.
4. Create a Play App Signing / upload keystore and configure release signing.
5. Review Firebase Auth, Firestore, Storage and FCM security.
6. Add a real app icon and Android 12+ splash/branding assets.
7. Add Privacy Policy and Data Safety disclosures in Play Console.
8. Test the release build on multiple Android devices.

## Build AAB

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

Output:

`build/app/outputs/bundle/release/app-release.aab`

## Important

The current project uses Google's AdMob test IDs. Do not publish the app with test IDs; replace them before production release.
