# 📋 MarketMate Setup Checklist

**Print this page or keep it open while setting up Firebase**

---

## ✅ COMPLETED (by AI Agent)

- [x] Project structure created
- [x] Dependencies installed (197 packages)
- [x] Theme & styling configured
- [x] Utilities & validators created
- [x] AndroidManifest.xml configured
- [x] Fonts downloaded (Poppins family)
- [x] Documentation written
- [x] Verification script created

---

## ⏳ YOUR TASKS (Firebase Setup)

### Task 1: Create Firebase Project

- [ ] Go to https://console.firebase.google.com
- [ ] Click "Add project"
- [ ] Enter project name: `MarketMate` (or your choice)
- [ ] Disable Google Analytics (optional)
- [ ] Click "Create project"
- [ ] Wait for project creation to complete

### Task 2: Enable Authentication

- [ ] In Firebase Console, go to **Authentication**
- [ ] Click "Get Started"
- [ ] Click "Sign-in method" tab
- [ ] Find "Email/Password" provider
- [ ] Click to enable it
- [ ] Toggle "Email/Password" ON
- [ ] Click "Save"

### Task 3: Create Realtime Database

- [ ] Go to **Realtime Database**
- [ ] Click "Create Database"
- [ ] Choose location: **United States (us-central1)** (or closest)
- [ ] Start in **test mode**
- [ ] Click "Enable"
- [ ] **COPY DATABASE URL** (e.g., https://marketmate-xxxxx.firebaseio.com)
  - Write here: _________________________________

### Task 4: Create Cloud Firestore

- [ ] Go to **Firestore Database**
- [ ] Click "Create database"
- [ ] Start in **test mode**
- [ ] Choose **same location** as Realtime Database
- [ ] Click "Enable"

### Task 5: Enable Cloud Storage

- [ ] Go to **Storage**
- [ ] Click "Get started"
- [ ] Start in **test mode**
- [ ] Click "Done"

### Task 6: Upgrade to Blaze Plan (for Cloud Functions)

- [ ] Go to **Project Settings** (gear icon) → **Usage and billing**
- [ ] Click "Modify plan"
- [ ] Select **Blaze (Pay as you go)**
- [ ] Add billing account (don't worry, free tier is generous)
- [ ] Confirm upgrade

### Task 7: Register Android App

- [ ] In Project Settings, go to "Your apps" section
- [ ] Click **Android icon** (robot)
- [ ] Android package name: `com.example.market_mate`
- [ ] App nickname: `MarketMate Android` (optional)
- [ ] Leave SHA-1 blank (for now)
- [ ] Click "Register app"
- [ ] Click "Download google-services.json"
- [ ] **Save the file** (we'll place it in next task)

### Task 8: Place google-services.json

- [ ] Open your terminal
- [ ] Run this command:
  ```bash
  # Replace ~/Downloads with actual download location
  cp ~/Downloads/google-services.json /Users/FarukBaba/flutter_projects/market_mate/android/app/
  ```
- [ ] Verify file exists:
  ```bash
  ls -la /Users/FarukBaba/flutter_projects/market_mate/android/app/google-services.json
  ```

### Task 9: Copy Firebase Credentials

From Firebase Console → **Project Settings** → **General** tab:

- [ ] **Project ID:**
  - Copy: _________________________________
  
- [ ] **Web API Key:**
  - Copy: _________________________________

- [ ] Scroll down to "Your apps" → Android app
- [ ] **Android App ID** (looks like 1:123456789:android:abc123):
  - Copy: _________________________________

From Firebase Console → **Cloud Messaging** tab:

- [ ] **Sender ID:**
  - Copy: _________________________________

### Task 10: Update env_config.dart

- [ ] Open: `lib/src/core/config/env_config.dart`
- [ ] Replace `YOUR_PROJECT_ID` with your Project ID
- [ ] Replace `YOUR_WEB_API_KEY` with your Web API Key
- [ ] Replace `YOUR_PROJECT_ID` in Database URL with your Project ID
- [ ] Replace `YOUR_SENDER_ID` with your Sender ID
- [ ] Replace `YOUR_ANDROID_APP_ID` with your Android App ID
- [ ] Save the file

---

## ⏳ YOUR TASKS (Google Maps Setup)

### Task 11: Enable Maps SDK for Android

- [ ] Go to https://console.cloud.google.com
- [ ] Make sure your Firebase project is selected (top bar)
- [ ] Click **APIs & Services** → **Library**
- [ ] Search for: `Maps SDK for Android`
- [ ] Click on it
- [ ] Click "Enable"

### Task 12: Create Google Maps API Key

- [ ] Go to **APIs & Services** → **Credentials**
- [ ] Click "Create Credentials" → "API Key"
- [ ] **COPY THE API KEY IMMEDIATELY**
  - Write here: _________________________________

### Task 13: Restrict API Key (Recommended)

- [ ] Click "Restrict Key" (or "Edit API Key")
- [ ] Under "Application restrictions":
  - [ ] Select "Android apps"
  - [ ] Click "Add an item"
  - [ ] Package name: `com.example.market_mate`
  - [ ] SHA-1: Leave blank (add later for production)
- [ ] Under "API restrictions":
  - [ ] Select "Restrict key"
  - [ ] Check: "Maps SDK for Android"
- [ ] Click "Save"

### Task 14: Update AndroidManifest.xml

- [ ] Open: `android/app/src/main/AndroidManifest.xml`
- [ ] Find line: `android:value="YOUR_GOOGLE_MAPS_API_KEY"`
- [ ] Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key
- [ ] Save the file

---

## ⏳ YOUR TASKS (Final Verification)

### Task 15: Verify Setup

- [ ] Open terminal in project directory
- [ ] Run: `./verify_setup.sh`
- [ ] Ensure all items show ✅
- [ ] If any show ❌, complete the relevant task above

### Task 16: Test Run

- [ ] Connect your Android device via USB
- [ ] Enable USB Debugging on device
- [ ] Run: `flutter devices`
- [ ] Verify your device is listed
- [ ] Run: `flutter run`
- [ ] Wait for build to complete
- [ ] App should launch on your device
- [ ] You should see MarketMate splash screen

---

## 🎉 SUCCESS CRITERIA

App launches successfully when you see:

- ✅ MarketMate logo (blue delivery truck icon)
- ✅ "MarketMate" text
- ✅ "Connect. Deliver. Earn." tagline
- ✅ Loading spinner
- ✅ No error messages in console
- ✅ Console shows: "✅ Firebase initialized successfully"

---

## ❌ IF SOMETHING GOES WRONG

### Error: "Default FirebaseApp is not initialized"

- [ ] Check `google-services.json` is in `android/app/`
- [ ] Run: `flutter clean && flutter pub get`
- [ ] Try again

### Error: Maps not showing

- [ ] Verify API key in AndroidManifest.xml
- [ ] Check Maps SDK is enabled in Cloud Console
- [ ] Wait 5 minutes for API key activation

### Build errors

- [ ] Run: `cd android && ./gradlew clean && cd ..`
- [ ] Run: `flutter clean`
- [ ] Run: `flutter pub get`
- [ ] Try: `flutter run` again

---

## 📞 WHEN COMPLETE

Once all tasks are checked and app runs successfully:

1. Take a screenshot of the splash screen
2. Note any errors in console (if any)
3. Ready to proceed to **Phase 2: Data Models**!

---

**Estimated Time:** 45-60 minutes  
**Difficulty:** Medium  
**Prerequisites:** None (we'll guide you step-by-step)

---

**Last Updated:** December 22, 2025
