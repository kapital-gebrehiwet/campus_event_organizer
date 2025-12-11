# Firebase Integration - Complete Setup Guide

## ✅ What Has Been Done

### 1. Dependencies Added
- ✅ `firebase_core` - Firebase initialization
- ✅ `firebase_auth` - User authentication
- ✅ `cloud_firestore` - Database for events, registrations, payments
- ✅ `firebase_storage` - For future image uploads

### 2. Code Updates
- ✅ **main.dart** - Firebase initialization
- ✅ **AuthService** - Now uses Firebase Authentication
- ✅ **EventService** - Now uses Cloud Firestore
- ✅ **PaymentService** - Now uses Cloud Firestore
- ✅ **AuthProvider** - Updated to work with Firebase
- ✅ **Models** - Updated to handle Firestore Timestamps
- ✅ **Android Configuration** - Google Services plugin added

## 📋 Step-by-Step Setup Instructions

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"**
3. Project name: `Campus Event Organizer`
4. Continue → Disable Analytics (optional) → Create project

### Step 3: Register Android App
1. In Firebase Console → **Project Overview** → Click **Android icon**
2. **Package name**: `com.example.campus_event_organizer`
   - Find this in `android/app/build.gradle.kts` → `applicationId`
3. **App nickname**: `Campus Event Organizer Android`
4. Click **Register app**
5. **Download `google-services.json`**
6. **Place it in**: `android/app/google-services.json`

### Step 4: Register Web App (for Chrome/Web testing)
1. In Firebase Console → **Add app** → **Web** (</> icon)
2. **App nickname**: `Campus Event Organizer Web`
3. **Register app**
4. Copy the Firebase config (you'll need this for `firebase_options.dart`)

### Step 5: Enable Authentication
1. Firebase Console → **Authentication** → **Get started**
2. **Sign-in method** tab → **Email/Password** → **Enable** → **Save**

### Step 6: Create Firestore Database
1. Firebase Console → **Firestore Database** → **Create database**
2. Choose **Start in test mode** (for development)
3. Select **Cloud Firestore location** (closest to your users)
4. Click **Enable**

### Step 7: Set Firestore Security Rules
1. Firestore Database → **Rules** tab
2. Replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Events collection
    match /events/{eventId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'UserRole.admin';
    }
    
    // Event registrations
    match /event_registrations/{registrationId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Payments
    match /payments/{paymentId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

3. Click **Publish**

### Step 8: Configure Firebase Options (Choose ONE method)

#### Method A: Using FlutterFire CLI (Recommended)
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```
- Select your Firebase project
- Select platforms: Android, iOS (if needed), Web
- This automatically generates `lib/firebase_options.dart`

#### Method B: Manual Configuration
1. Copy Firebase config from Web app setup (Step 4)
2. Create `lib/firebase_options.dart` with your config:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.campusEventOrganizer',
  );
}
```

### Step 9: Update Web Configuration
1. Open `web/index.html`
2. Add before `</body>` tag:

```html
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-firestore-compat.js"></script>
```

### Step 10: Create Default Admin User
After running the app for the first time, create the admin user:

**Option 1: Through Firebase Console**
1. Authentication → Users → Add user
2. Email: `admin@campus.edu`
3. Password: `admin123`
4. Firestore → users → Add document
5. Document ID: (Firebase Auth UID)
6. Fields:
   - `email`: `admin@campus.edu`
   - `name`: `Admin User`
   - `role`: `UserRole.admin`

**Option 2: Through App**
- Register as admin through the app
- Or use the `initializeDefaultAdmin()` method (call it once)

### Step 11: Test the Setup
```bash
# Clean and rebuild
flutter clean
flutter pub get

# Run on web (easiest for testing)
flutter run -d chrome

# Or run on Android
flutter run
```

## 🔍 Verify Setup

1. **Check Firebase Console**:
   - Authentication → Users (should see registered users)
   - Firestore Database → Data (should see collections: users, events, etc.)

2. **Test Features**:
   - Register a new user
   - Login with credentials
   - Create an event (as admin)
   - Register for event (as student)
   - Check Firestore for data

## 📊 Firestore Collections Structure

### `users` Collection
```
users/{userId}
  - id: string
  - email: string
  - name: string
  - role: string (UserRole.admin or UserRole.student)
  - studentRole: string? (StudentRole.player or StudentRole.audience)
  - studentId: string?
```

### `events` Collection
```
events/{eventId}
  - id: string
  - title: string
  - description: string
  - dateTime: Timestamp
  - location: string
  - playerFee: number
  - audienceFee: number
  - maxPlayers: number
  - maxAudience: number
  - status: string
  - adminId: string
  - adminName: string
  - createdAt: Timestamp
```

### `event_registrations` Collection
```
event_registrations/{registrationId}
  - id: string
  - eventId: string
  - userId: string
  - userName: string
  - role: string
  - amountPaid: number
  - registeredAt: Timestamp
```

### `payments` Collection
```
payments/{paymentId}
  - id: string
  - eventId: string
  - userId: string
  - amount: number
  - status: string
  - createdAt: Timestamp
  - completedAt: Timestamp?
  - transactionId: string?
```

## 🚨 Troubleshooting

### Error: "FirebaseOptions not found"
- Make sure `firebase_options.dart` exists and is properly configured
- Run `flutterfire configure` to auto-generate it

### Error: "google-services.json not found"
- Ensure `google-services.json` is in `android/app/` folder
- Check that `apply plugin: 'com.google.gms.google-services'` is in `app/build.gradle.kts`

### Error: "Permission denied" in Firestore
- Check Firestore security rules
- Make sure user is authenticated
- Verify user role in Firestore users collection

### Data not syncing
- Check internet connection
- Verify Firestore rules allow read/write
- Check Firebase Console for errors

## ✨ Benefits of Firebase Integration

1. **Real-time Data**: Events update automatically across all devices
2. **Secure Authentication**: Firebase handles password security
3. **Scalable Database**: Firestore scales automatically
4. **Cloud Storage**: Data stored in the cloud, accessible from anywhere
5. **Offline Support**: Firestore works offline (can be enabled)
6. **Analytics**: Track user behavior (if enabled)

## 🎯 Next Steps

1. Complete Firebase setup following steps above
2. Test authentication flow
3. Create test events
4. Test registration and payment flow
5. Monitor Firebase Console for data

Your app is now ready to use Firebase! 🚀


