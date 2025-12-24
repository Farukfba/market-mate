# MarketMate - Complete Setup Guide

## 📋 Prerequisites Checklist

Before proceeding, ensure you have:
- [ ] Flutter SDK installed (3.0.0 or higher)
- [ ] Android Studio or VS Code with Flutter extensions
- [ ] Firebase account (https://console.firebase.google.com)
- [ ] Google Cloud Console access
- [ ] Physical Android device (for testing location & notifications)
- [ ] Node.js 16+ (for Cloud Functions)
- [ ] Firebase CLI installed (`npm install -g firebase-tools`)

---

## 🔧 Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to https://console.firebase.google.com
2. Click **"Add project"**
3. Project name: `marketmate` (or your choice)
4. Disable Google Analytics (optional)
5. Click **"Create project"**

### 1.2 Enable Firebase Services

#### Authentication
1. Firebase Console → **Authentication** → **Get Started**
2. Click **"Sign-in method"** tab
3. Enable **"Email/Password"**
4. Save changes

#### Realtime Database
1. Firebase Console → **Realtime Database** → **Create Database**
2. Choose location: **United States (us-central1)** or closest to you
3. Start in **test mode** (we'll add security rules later)
4. Click **"Enable"**
5. **Copy your database URL** (e.g., `https://marketmate-xxxxx.firebaseio.com`)

#### Cloud Firestore
1. Firebase Console → **Firestore Database** → **Create database**
2. Start in **test mode**
3. Choose **same location** as Realtime Database
4. Click **"Enable"**

#### Cloud Storage
1. Firebase Console → **Storage** → **Get started**
2. Start in **test mode**
3. Click **"Done"**
4. **Note:** Storage is included in the FREE Spark plan (5GB storage, 1GB/day downloads)

#### Cloud Functions (Optional for now)
**Cloud Functions require Blaze plan upgrade, but we can skip this for development:**
- ✅ You can develop and test the app without Cloud Functions initially
- ✅ We'll use Realtime Database triggers instead (included in free tier)
- ⏸️ For production deployment, you'll eventually need Cloud Functions for:
  - Push notifications
  - Server-side validation
  - Automated tasks

**To upgrade later (optional):**
1. Go to Firebase Console → Project Settings → Usage and billing
2. Click "Modify plan" → Select "Blaze"
3. Note: Firebase free tier is generous; you won't be charged for small usage

---

## 🤖 Step 2: Android App Configuration

### 2.1 Register Android App

1. Firebase Console → Project Settings (⚙️ icon) → **Your apps**
2. Click Android icon to add Android app
3. Fill in details:
   - **Android package name:** `com.example.market_mate`
   - **App nickname:** MarketMate Android (optional)
   - **Debug signing certificate SHA-1:** (optional for now)
4. Click **"Register app"**

### 2.2 Download google-services.json

1. Click **"Download google-services.json"**
2. **Save the file** - you'll place it in the next step

### 2.3 Place google-services.json

**CRITICAL:** Place the downloaded file here:
```
market_mate/
  android/
    app/
      google-services.json  ← Place file HERE
```

**Command:**
```bash
# From your project root
cp ~/Downloads/google-services.json android/app/
```

---

## 🗺️ Step 3: Google Maps API Setup

### 3.1 Enable Maps SDK for Android

1. Go to https://console.cloud.google.com
2. Select your Firebase project
3. Navigate to **APIs & Services** → **Library**
4. Search for **"Maps SDK for Android"**
5. Click **"Enable"**

### 3.2 Create API Key

1. Go to **APIs & Services** → **Credentials**
2. Click **"Create Credentials"** → **API Key**
3. **Copy the API key** immediately
4. Click **"Restrict Key"** (recommended)
5. Under "Application restrictions":
   - Select **"Android apps"**
   - Click **"Add an item"**
   - Package name: `com.example.market_mate`
   - SHA-1: Leave blank for now (add later for production)
6. Under "API restrictions":
   - Select **"Restrict key"**
   - Check: **Maps SDK for Android**
7. Click **"Save"**

### 3.3 Add API Key to AndroidManifest.xml

**File:** `android/app/src/main/AndroidManifest.xml`

Add this inside the `<application>` tag:

```xml
<application>
    <!-- Add this meta-data tag -->
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
    
    <!-- Existing code... -->
</application>
```

**Replace** `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key.

---

## 🔐 Step 4: Configure Firebase in Flutter App

### 4.1 Update env_config.dart

**File:** `lib/src/core/config/env_config.dart`

Get these values from Firebase Console → Project Settings:

```dart
static const String firebaseProjectId = 'your-project-id';
static const String firebaseWebApiKey = 'your-web-api-key';
static const String firebaseDatabaseUrl = 'https://your-project-id-default-rtdb.firebaseio.com';
static const String firebaseMessagingSenderId = 'your-sender-id';
static const String firebaseAppIdAndroid = 'your-android-app-id';
static const String googleMapsApiKeyAndroid = 'YOUR_GOOGLE_MAPS_API_KEY';
```

**Where to find these:**
- **Project ID:** Firebase Console → Project Settings → General (already filled: `marketmate-bd1f0`)
- **Web API Key:** Firebase Console → Project Settings → General (scroll down, looks like `AIzaSy...`)
  - **Can't find it?** See `FIND_WEB_API_KEY.md` for detailed guide with screenshots
- **Database URL:** Realtime Database → Copy from top of page (already filled)
- **Messaging Sender ID:** Project Settings → General (already filled: `988060007284`)
- **Android App ID:** Project Settings → Your apps → Android app (already filled)

---

## 📦 Step 5: Install Dependencies

Run these commands in your project directory:

```bash
# Install Flutter dependencies
flutter pub get

# Clean and rebuild (if needed)
flutter clean
flutter pub get
```

---

## 🏃 Step 6: Run the App

### 6.1 Connect Android Device

1. Enable **Developer Options** on your Android device
2. Enable **USB Debugging**
3. Connect via USB
4. Accept the debugging prompt on your device

### 6.2 Verify Device Connection

```bash
flutter devices
```

You should see your Android device listed.

### 6.3 Run the App

```bash
flutter run
```

You should see the MarketMate splash screen!

---

## ✅ Verification Checklist

After completing all steps, verify:

- [ ] App launches and shows splash screen
- [ ] No Firebase initialization errors in console
- [ ] `google-services.json` is in `android/app/`
- [ ] Google Maps API key is in `AndroidManifest.xml`
- [ ] `env_config.dart` has all Firebase credentials
- [ ] `flutter pub get` runs without errors

---

## 🚨 Troubleshooting

### Error: "Default FirebaseApp is not initialized"
- Check that `google-services.json` is in correct location
- Verify Firebase credentials in `env_config.dart`
- Run `flutter clean && flutter pub get`

### Error: "No Firebase App '[DEFAULT]' has been created"
- Ensure `FirebaseConfig.initialize()` is called before `runApp()`
- Check Firebase Console project ID matches your config

### Google Maps not showing
- Verify API key is correct in `AndroidManifest.xml`
- Ensure Maps SDK for Android is enabled in Google Cloud Console
- Check API key restrictions allow your package name

### Build errors
- Run `flutter clean`
- Delete `android/.gradle` and `android/app/build` folders
- Run `flutter pub get`
- Try `flutter run` again

---

## 📱 Android Permissions

The following permissions are already configured in `AndroidManifest.xml`:

- ✅ Internet access
- ✅ Location (fine & coarse)
- ✅ Camera (for document upload)
- ✅ External storage (for images)

---

## 🎯 Next Steps

After successful setup, the app structure is ready for:

1. ✅ **Data Models** - User, Agent, Request, Task, etc.
2. ✅ **Services Layer** - Firebase services, Location, FCM
3. ✅ **Repository Layer** - Data access abstraction
4. ✅ **BLoC State Management** - Business logic
5. ✅ **UI Components** - Screens and widgets

---

## 📞 Need Help?

If you encounter issues:
1. Check the troubleshooting section
2. Review Firebase Console for any service status issues
3. Ensure all API keys and credentials are correct
4. Verify Flutter SDK version: `flutter --version`

---

**Last Updated:** December 22, 2025
