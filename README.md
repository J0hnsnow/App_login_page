# Nduthi

Flutter client for a motorcycle ride-hailing platform.

## Architecture

The client is organized around independently evolvable feature modules:

- `lib/app`: application composition and global configuration
- `lib/core`: shared services and contracts
- `lib/features/auth`: authentication UI and domain integration
- `lib/features/ride`: ride discovery, mapping, and trip flows

Firebase and Maps are accessed through service boundaries so that these
integrations can later be replaced by API gateways or independently deployed
backend services without coupling them to presentation widgets.

## Local setup

1. Install Flutter 3.50 or newer and Android Studio/JDK 17 or newer.
2. Run `flutter pub get`.
3. Add the Android Maps key to `android/local.properties`:

   ```properties
   GOOGLE_MAPS_API_KEY=your_restricted_android_maps_key
   ```

4. For iOS, set `GMS_API_KEY` in the local Xcode build environment or in an
   untracked xcconfig override. Restrict each key to its platform and package
   identifier.
5. Keep `android/app/google-services.json` and the iOS Firebase configuration
   aligned with the Firebase project and application identifiers.
6. Pass the Maps key to Dart when running or building:

   ```text
   flutter run --dart-define=GOOGLE_MAPS_API_KEY=your_restricted_maps_key
   ```

7. Register the Android and iOS apps in Firebase App Check. Use debug
   providers for development and Play Integrity/App Attest for release builds.
   Enforce App Check in Firebase Console for Firestore and Cloud Functions.

The ride client uses callable Firebase Functions and live Firestore snapshots.
The backend is structured as independently packageable services:

- `backend/services/pricing`: server-owned fare calculation
- `backend/services/ride`: request validation
- `backend/services/dispatch`: nearest-driver selection
- `backend/functions`: Firebase deployment assembly and transaction APIs

## Backend setup

1. Install Node.js 20 or newer and Firebase CLI.
2. Run `npm install` from `backend`.
3. Deploy with `firebase deploy --only functions,firestore:rules`.
4. Provision driver documents through a trusted admin process; client users
   cannot create or modify driver records.
5. Enforce App Check for Firestore and Cloud Functions in Firebase Console.

Run backend checks from `backend`:

```text
npm run build
npm test
npm audit --omit=dev
firebase emulators:exec --only firestore --project demo-nduthi "npm run test:rules"
```

## Verification

Run all checks before completing a milestone:

```text
flutter analyze
flutter test
flutter build apk --debug
```
