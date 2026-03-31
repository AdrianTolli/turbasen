# Turbasen - Norwegian Hiking App

A Flutter app for discovering and checking in at Norwegian hiking destinations. View destinations on a Mapbox map, check in when you're within 100m, upload a photo, and track your progress.

## Tech Stack

- **Flutter** — cross-platform UI
- **Firebase** — Auth (Google/Apple), Firestore, Storage
- **Mapbox** — interactive map with destination markers
- **Riverpod** — state management with real-time streams
- **Geolocator** — location tracking and proximity checks

## Prerequisites

- Flutter SDK (3.9+)
- Firebase project with Auth, Firestore, and Storage enabled
- Mapbox account with public + secret tokens
- Android Studio / Xcode for platform builds

## Setup

### 1. Firebase

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** with Google and Apple sign-in providers
3. Enable **Cloud Firestore** and **Firebase Storage**
4. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
5. Run `flutterfire configure` in the project root to generate `lib/firebase_options.dart`
6. For Android Google Sign-In, add your SHA-1 fingerprint in Firebase Console > Project Settings

### 2. Mapbox

1. Get your **public token** and **secret download token** from [account.mapbox.com](https://account.mapbox.com)
2. Set your public token in `lib/utils/constants.dart`:
   ```dart
   const String kMapboxPublicToken = 'pk.your_token_here';
   ```
3. **Android**: Add to `android/gradle.properties`:
   ```
   MAPBOX_DOWNLOADS_TOKEN=sk.your_secret_token
   ```
   And in `android/app/src/main/AndroidManifest.xml`, ensure internet permission is present.

4. **iOS**: Add to `~/.netrc`:
   ```
   machine api.mapbox.com
   login mapbox
   password sk.your_secret_token
   ```

### 3. Platform Configuration

#### Android (`android/app/src/main/AndroidManifest.xml`)
Permissions are already configured for location, camera, and internet access.

#### iOS (`ios/Runner/Info.plist`)
Usage descriptions are already configured for location, camera, and photo library.

### 4. Seed Destinations

Option A — Use the seed script:
```bash
npm install firebase-admin
export GOOGLE_APPLICATION_CREDENTIALS=path/to/serviceAccountKey.json
node seed.js
```

Option B — Manually add destinations in Firebase Console under the `destinations` collection with fields: `name`, `description`, `latitude`, `longitude`, `elevation`, `imageUrl`.

### 5. Run

```bash
flutter pub get
flutter run
```

## Architecture

- **Models** — Data classes with Firestore serialization
- **Services** — Direct Firebase interaction (auth, firestore, storage, location)
- **Providers** — Riverpod StreamProviders for reactive UI updates
- **Screens** — Login, Map, Destination Detail, Check-in Dialog, Profile
- **No repository layer** — 3 collections don't warrant the abstraction

## Firestore Collections

- `users/{userId}` — display name, email, photo URL
- `destinations/{id}` — name, description, lat/lng, elevation, image URL
- `checkins/{id}` — userId, destinationId, userName, imageUrl, timestamp
