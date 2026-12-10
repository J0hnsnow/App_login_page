# Release checklist

## Android

- Replace `com.example.flutter_nduthi` with the production application ID.
- Create a release keystore and copy `android/key.properties.example` to
  `android/key.properties`.
- Restrict the Android Maps key to the production package and Maps APIs.
- Restrict the Firebase Android API key to the production package and
  authorized signing certificates.
- Register the production apps with Firebase App Check and enforce it for
  Firestore and Cloud Functions.
- Upload the release signing key and configure Play App Signing.
- Run `flutter build appbundle --release`.
- Test the bundle on a physical Android device.

## iOS

- Add `ios/Runner/GoogleService-Info.plist` from the production Firebase app.
- Set `GMS_API_KEY` in an untracked xcconfig or Xcode build configuration.
- Set the production bundle identifier and signing team.
- Run `pod install` and `flutter build ios --release --no-codesign` on macOS.
- Archive and distribute through App Store Connect.

## Backend and operations

- Deploy Functions and Firestore rules from `backend`.
- Provision driver records through a trusted admin process.
- Confirm Cloud Functions, Firestore, Maps, and Firebase quotas and budgets.
- Review the privacy policy and terms for the operating jurisdiction.
- Validate crash reporting, analytics, and alert routing in a release build.
