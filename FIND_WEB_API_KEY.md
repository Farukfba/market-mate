# 🔍 Finding Your Firebase Web API Key

## Quick Answer

Your **Firebase Web API Key** is located in Firebase Console:

### Steps:
1. Go to https://console.firebase.google.com
2. Select your project: **marketmate-bd1f0**
3. Click the **⚙️ gear icon** (Settings) → **Project Settings**
4. Stay on the **"General"** tab
5. Scroll down slightly

### You'll see:
```
Project ID: marketmate-bd1f0
Web API Key: AIza************************  ← Copy this!
Project number: 988060007284
Support email: your-email@gmail.com
```

## Screenshot Guide

```
┌─────────────────────────────────────────┐
│ Project Settings                    ⚙️  │
├─────────────────────────────────────────┤
│ General | Cloud Messaging | ...         │
├─────────────────────────────────────────┤
│                                         │
│ Your project                            │
│ ┌─────────────────────────────────────┐ │
│ │ Public-facing name: MarketMate      │ │
│ │ Project ID: marketmate-bd1f0        │ │
│ │ Web API Key: AIza...  ← HERE!       │ │
│ │ Project number: 988060007284        │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

## What It Looks Like

The Web API Key typically starts with `AIza` and is about 39 characters long:
- Example format: `AIzaSyB_lRTT7OJl8xQCyd3SACYJ63MCFkl1iEQ`

## Common Confusion

❌ **NOT** the Google Maps API Key (that's different)
❌ **NOT** the Server Key (that's in Cloud Messaging tab)
✅ **YES** - The "Web API Key" in General tab

## Once You Have It

Update this file: `lib/src/core/config/env_config.dart`

Replace this line:
```dart
static const String firebaseWebApiKey = 'YOUR_WEB_API_KEY';
```

With:
```dart
static const String firebaseWebApiKey = 'AIza...your-actual-key';
```

## What It's Used For

- 🔐 Firebase Authentication (login, signup, password reset)
- 📱 Firebase SDK initialization
- 🔒 Secure Firebase service communication
- ✅ Required for the app to run

---

**Need help?** If you still can't find it, send me a screenshot of your Firebase Project Settings page.
