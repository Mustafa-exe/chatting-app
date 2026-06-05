# Fix Firebase Authentication - Get SHA-1 Fingerprint

## The Problem
```
API key not valid. Please pass a valid API key.
```

This happens because Firebase needs your app's SHA-1 fingerprint for security.

## Solution: Add SHA-1 Fingerprint to Firebase

### Step 1: Get SHA-1 Fingerprint

Run this command in your project directory:

**For Debug (Development):**
```bash
cd android
gradlew signingReport
```

Or use keytool directly:
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

Look for the SHA-1 fingerprint in the output (it looks like: `AA:BB:CC:DD:...`)

### Step 2: Add SHA-1 to Firebase

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select project: **chattingapp-fbb0e**
3. Click on **Project Settings** (gear icon)
4. Scroll down to **Your apps** section
5. Find your Android app: `com.example.better_whatsapp`
6. Click **Add fingerprint**
7. Paste your SHA-1 fingerprint
8. Click **Save**
9. Download the new `google-services.json` and replace the old one

### Step 3: Verify API Key Restrictions

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select project: **chattingapp-fbb0e**
3. Go to **APIs & Services** → **Credentials**
4. Find your API key: `AIzaSyD0MYmrc-atjeI2VB-pW6NycFbHq08roD8`
5. Click on it to edit
6. Under **API restrictions**, make sure these APIs are enabled:
   - Firebase Authentication API
   - Identity Toolkit API
   - Token Service API
7. Under **Application restrictions**:
   - Select **Android apps**
   - Add package name: `com.example.better_whatsapp`
   - Add your SHA-1 fingerprint
8. Click **Save**

### Step 4: Enable Required APIs

Go to [Google Cloud Console](https://console.cloud.google.com) → **APIs & Services** → **Library**

Enable these APIs:
- ✅ **Identity Toolkit API** (required for authentication)
- ✅ **Cloud Firestore API**
- ✅ **Firebase Authentication API**

### Step 5: Clean and Rebuild

```bash
flutter clean
flutter pub get
cd android
gradlew clean
cd ..
flutter run
```

## Quick Alternative: Use Unrestricted API Key (Not Recommended for Production)

If you just want to test quickly:

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select project: **chattingapp-fbb0e**
3. Go to **APIs & Services** → **Credentials**
4. Click **CREATE CREDENTIALS** → **API key**
5. Copy the new unrestricted key
6. Replace the `current_key` value in `google-services.json`
7. **DO NOT USE THIS IN PRODUCTION!**

## Test Authentication

After completing the steps above, try signing up again with a test account:
- Email: test@example.com
- Password: Test123456

The signup should now work!
