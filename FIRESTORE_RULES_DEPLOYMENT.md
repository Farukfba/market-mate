# Firebase Rules Deployment Guide

## Issues

### 1. Chat Messages Permission Denied
**Error:** `[cloud_firestore/permission-denied] The caller does not have permission to execute the specified operation.`

### 2. Storage Upload Errors
**Error:** `StorageException: Object does not exist at location. Code: -13010 HttpResult: 404`

Both issues occur because Firebase security rules exist locally but **are NOT deployed** to your Firebase project.

---

## Quick Fix (5 minutes)

### Deploy Firestore Rules (For Chat)

1. **Go to Firebase Console:**
   - https://console.firebase.google.com
   - Select your `market-mate` project

2. **Navigate to Firestore Rules:**
   - Click "Firestore Database" → "Rules" tab

3. **Copy & Paste:**
   - Open `firestore.rules` in this project
   - Copy all contents
   - Paste into Firebase Console
   - Click **"Publish"**

### Deploy Storage Rules (For Images/Photos)

1. **Still in Firebase Console:**
   - Click "Storage" → "Rules" tab

2. **Copy & Paste:**
   - Open `storage.rules` in this project
   - Copy all contents
   - Paste into Firebase Console
   - Click **"Publish"**

**Done!** Try uploading a profile photo or sending a chat message now. ✅

---

## Alternative: Using Firebase CLI

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize (if not done)
firebase init firestore
firebase init storage

# Deploy both rules
firebase deploy --only firestore:rules,storage:rules
```

---

## What These Rules Allow

### Firestore (Chat Messages)
✅ Users can send/read messages in chats they're participants in  
✅ Messages can only be created by authenticated users  
✅ Sender ID must match authenticated user  

### Storage (File Uploads)
✅ **Profile photos:** Users can upload their own photos (5MB max)  
✅ **Chat images:** Authenticated users can upload chat images (5MB max)  
✅ **Agent documents:** Agents can upload verification docs (10MB max)  
✅ **File types:** Images (jpg, png, etc.) and PDFs only  

---

## Testing After Deployment

1. **Profile Photo:**
   - Go to Profile screen
   - Tap camera icon
   - Upload a photo ✅

2. **Chat Image:**
   - Open a chat
   - Tap attachment icon → Photo
   - Send image ✅

3. **Chat Messages:**
   - Type a text message
   - Send ✅

---

## Troubleshooting

**Still getting errors?**

1. **Check you're logged in:**
   - Verify user is authenticated in the app
   - Check Firebase Console → Authentication → Users

2. **Check rules deployed:**
   - Firebase Console → Firestore → Rules (should show your rules)
   - Firebase Console → Storage → Rules (should show your rules)

3. **Check file paths:**
   - Profile photos: `profile_photos/{userId}/{fileName}`
   - Chat images: `chat_images/{chatId}/{messageId}/{fileName}`

4. **Check file size:**
   - Images: Max 5MB
   - Documents: Max 10MB

---

## Current Rules Summary

```
Firestore:
  /chats/{chatId}
    - Read/Write: Participants only
    /messages/{messageId}
      - Create: Authenticated users (senderId must match auth.uid)

Storage:
  /profile_photos/{userId}/{fileName}
    - Upload: User can upload their own (5MB, images only)
  
  /chat_images/{chatId}/{messageId}/{fileName}
    - Upload: Any authenticated user (5MB, images only)
```
