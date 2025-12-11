# Firebase Setup Guide - Step by Step

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: `Campus Event Organizer`
4. Click **Continue**
5. **Disable Google Analytics** (or enable if you want it) - Click **Continue**
6. Click **Create project**
7. Wait for project to be created, then click **Continue**

## Step 2: Register Android App

1. In Firebase Console, click the **Android icon** (or "Add app" → Android)
2. **Android package name**: `com.example.campus_event_organizer`
   - You can find this in `android/app/build.gradle.kts` → `applicationId`
3. **App nickname** (optional): `Campus Event Organizer Android`
4. **Debug signing certificate SHA-1** (optional for now)
5. Click **Register app**

## Step 3: Download google-services.json

1. Download the `google-services.json` file
2. Place it in: `android/app/google-services.json`
   - **Important**: Place it directly in the `android/app/` folder, NOT in `android/app/src/`

## Step 4: Register iOS App (if needed)

1. In Firebase Console, click **"Add app"** → iOS
2. **iOS bundle ID**: Check in `ios/Runner.xcodeproj` or use `com.example.campusEventOrganizer`
3. **App nickname** (optional): `Campus Event Organizer iOS`
4. Click **Register app**
5. Download `GoogleService-Info.plist`
6. Place it in: `ios/Runner/GoogleService-Info.plist`

## Step 5: Register Web App (for Chrome/Web)

1. In Firebase Console, click **"Add app"** → Web (</> icon)
2. **App nickname**: `Campus Event Organizer Web`
3. **Also set up Firebase Hosting**: Uncheck (not needed for now)
4. Click **Register app**
5. Copy the Firebase configuration object (you'll need this)

## Step 6: Enable Authentication Methods

1. In Firebase Console, go to **Authentication** → **Sign-in method**
2. Enable the following providers:
   - **Email/Password**: Click → Enable → Save
   - (You can add more later like Google Sign-In, etc.)

## Step 7: Set up Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (for development)
   - **Note**: In production, you'll need to set up security rules
4. Choose a **Cloud Firestore location** (select closest to your users)
5. Click **Enable**

## Step 8: Set up Firestore Security Rules (Important!)

1. In Firestore Database, go to **Rules** tab
2. Replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Events collection - anyone authenticated can read, only admins can write
    match /events/{eventId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Event registrations - users can read their own, anyone can create
    match /event_registrations/{registrationId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Payments - users can read their own
    match /payments/{paymentId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

3. Click **Publish**

## Step 9: Install Firebase CLI (Optional but Recommended)

1. Install Node.js from [nodejs.org](https://nodejs.org/)
2. Open terminal/command prompt
3. Run: `npm install -g firebase-tools`
4. Login: `firebase login`

## Step 10: Install FlutterFire CLI

1. Open terminal in your project directory
2. Run: `dart pub global activate flutterfire_cli`
3. Run: `flutterfire configure`
   - Select your Firebase project
   - Select platforms: Android, iOS, Web
   - This will automatically configure your Firebase files

## Step 11: Update Android Configuration

1. Open `android/build.gradle.kts`
2. Add to `dependencies`:
```kotlin
dependencies {
    classpath("com.google.gms:google-services:4.4.2")
}
```

3. Open `android/app/build.gradle.kts`
4. Add at the bottom:
```kotlin
apply plugin: 'com.google.gms.google-services'
```

## Step 12: Update iOS Configuration (if using iOS)

1. Open `ios/Podfile`
2. Make sure platform is iOS 12.0 or higher
3. Run: `cd ios && pod install`

## Step 13: Update Web Configuration

1. Open `web/index.html`
2. Add Firebase SDK scripts before `</body>` tag:
```html
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-firestore-compat.js"></script>
```

## Step 14: Initialize Firebase in Flutter

1. Create `lib/firebase_options.dart` (FlutterFire CLI will do this)
2. Or manually create it with your Firebase config

## Step 15: Test the Setup

1. Run `flutter pub get`
2. Run `flutter run`
3. Check Firebase Console → Authentication → Users (should be empty initially)
4. Check Firestore Database → Data (should be empty initially)

## Troubleshooting

### Android Build Issues
- Make sure `google-services.json` is in `android/app/` folder
- Check that `apply plugin: 'com.google.gms.google-services'` is at the bottom of `app/build.gradle.kts`
- Clean build: `flutter clean && flutter pub get`

### iOS Issues
- Make sure `GoogleService-Info.plist` is in `ios/Runner/` folder
- Run `cd ios && pod install`
- Open Xcode and check for any signing issues

### Web Issues
- Make sure Firebase scripts are added to `web/index.html`
- Check browser console for errors

## Next Steps

After setup is complete, the code will be updated to use:
- Firebase Authentication for user login/registration
- Cloud Firestore for storing events, registrations, and payments
- Real-time data synchronization
- Secure authentication


