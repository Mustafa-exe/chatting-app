# Fix API Key Restrictions

## Current Error
```
[firebase_auth/unknown] An internal error has occurred. 
[ API key not valid. Please pass a valid API key. ]
```

## Root Cause
Your API key `AIzaSyD0MYmrc-atjeI2VB-pW6NycFbHq08roD8` has restrictions that don't match your app configuration.

## Solution: Update API Key Restrictions

### Method 1: Remove All Restrictions (Quick Test - Not for Production)

1. Go to [Google Cloud Console - Credentials](https://console.cloud.google.com/apis/credentials?project=chattingapp-fbb0e)
2. Find your API key: `AIzaSyD0MYmrc-atjeI2VB-pW6NycFbHq08roD8`
3. Click the **Edit** (pencil) icon
4. Under **Application restrictions**:
   - Select **None** (temporarily for testing)
5. Under **API restrictions**:
   - Select **Don't restrict key** (temporarily for testing)
6. Click **SAVE**
7. Wait 2-3 minutes for changes to propagate
8. Test your app again

### Method 2: Properly Configure Restrictions (Recommended)

1. Go to [Google Cloud Console - Credentials](https://console.cloud.google.com/apis/credentials?project=chattingapp-fbb0e)
2. Find your API key: `AIzaSyD0MYmrc-atjeI2VB-pW6NycFbHq08roD8`
3. Click the **Edit** (pencil) icon
4. Under **Application restrictions**:
   - Select **Android apps**
   - Click **ADD AN ITEM**
   - Package name: `com.example.better_whatsapp`
   - SHA-1 fingerprint: `BF:A5:FA:E7:74:A6:A6:21:54:AF:55:A1:3D:C8:13:88:BB:6E:F1:CF`
   - Click **DONE**
5. Under **API restrictions**:
   - Select **Restrict key**
   - Check these APIs:
     ✅ Identity Toolkit API
     ✅ Firebase Authentication API
     ✅ Cloud Firestore API
     ✅ Firebase Cloud Messaging API
     ✅ Cloud Storage
6. Click **SAVE**
7. Wait 2-3 minutes for changes to propagate

### Method 3: Create a New Unrestricted Key (Fastest)

1. Go to [Google Cloud Console - Credentials](https://console.cloud.google.com/apis/credentials?project=chattingapp-fbb0e)
2. Click **+ CREATE CREDENTIALS**
3. Select **API key**
4. Copy the new API key (e.g., `AIzaSyXXXXXXXXXXXXXXXX`)
5. Click **CLOSE**
6. Update your files with the new key:

**Update `google-services.json`:**
Replace the `current_key` value:
```json
"api_key": [
  {
    "current_key": "YOUR_NEW_API_KEY_HERE"
  }
]
```

**Update `firebase_options.dart`:**
Replace the `apiKey` value:
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_NEW_API_KEY_HERE',
  // ... rest stays the same
);
```

## After Updating

Run these commands:
```bash
flutter clean
flutter pub get
flutter run
```

## Test Again

1. Open the app
2. Enter email: test@example.com
3. Enter password: Test123456
4. Click Sign Up

The authentication should now work! ✅

## Important Notes

- API key changes can take 2-5 minutes to propagate
- If Method 1 works, you can add restrictions later using Method 2
- For production apps, always use Method 2 with proper restrictions
- Never commit unrestricted API keys to public repositories
