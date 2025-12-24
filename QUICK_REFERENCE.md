# 🚀 MarketMate - Quick Reference Card

## 📱 Essential Firebase Values Needed

### From Firebase Console → Project Settings → General:
```
Project ID:          ____________________
Web API Key:         ____________________
Android App ID:      ____________________
```

### From Firebase Console → Realtime Database:
```
Database URL:        https://____________-default-rtdb.firebaseio.com
```

### From Firebase Console → Cloud Messaging:
```
Sender ID:           ____________________
```

### From Google Cloud Console → Credentials:
```
Maps API Key:        ____________________
```

---

## 📝 Files to Update

### 1. Place Downloaded File:
```
✓ android/app/google-services.json
```

### 2. Update Configuration:
```
✓ lib/src/core/config/env_config.dart
  - firebaseProjectId
  - firebaseWebApiKey
  - firebaseDatabaseUrl
  - firebaseMessagingSenderId
  - firebaseAppIdAndroid
  - googleMapsApiKeyAndroid

✓ android/app/src/main/AndroidManifest.xml
  - Replace YOUR_GOOGLE_MAPS_API_KEY
```

---

## ⚡ Quick Commands

```bash
# Download fonts
cd assets/fonts && \
curl -L -o Poppins-Regular.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Regular.ttf" && \
curl -L -o Poppins-Medium.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Medium.ttf" && \
curl -L -o Poppins-SemiBold.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-SemiBold.ttf" && \
curl -L -o Poppins-Bold.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Bold.ttf" && \
cd ../..

# Install dependencies
flutter pub get

# Verify setup
./verify_setup.sh

# Run app
flutter run
```

---

## ✅ Setup Checklist

- [ ] Firebase project created
- [ ] Authentication enabled (Email/Password)
- [ ] Realtime Database created (test mode)
- [ ] Firestore created (test mode)
- [ ] Cloud Functions enabled (Blaze plan)
- [ ] Android app registered in Firebase
- [ ] google-services.json downloaded and placed
- [ ] Maps SDK for Android enabled
- [ ] Google Maps API key created
- [ ] env_config.dart updated with Firebase values
- [ ] AndroidManifest.xml updated with Maps API key
- [ ] Poppins fonts downloaded
- [ ] flutter pub get executed
- [ ] App runs successfully

---

## 🔗 Important Links

- Firebase Console: https://console.firebase.google.com
- Google Cloud Console: https://console.cloud.google.com
- Google Fonts (Poppins): https://fonts.google.com/specimen/Poppins
- Flutter Documentation: https://docs.flutter.dev

---

## 🆘 Quick Fixes

### App won't build?
```bash
flutter clean && flutter pub get
```

### Firebase errors?
```bash
# Check these files exist:
ls -la android/app/google-services.json
cat lib/src/core/config/env_config.dart | grep "YOUR"
```

### Maps not showing?
```bash
# Verify API key in manifest
grep "API_KEY" android/app/src/main/AndroidManifest.xml
```

---

**Ready?** Follow SETUP_GUIDE.md for detailed instructions!
