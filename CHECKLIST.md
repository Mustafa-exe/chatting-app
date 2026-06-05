# ChatFlow Setup Checklist

Use this checklist to track your setup progress.

## ✅ Setup Progress

### Prerequisites
- [ ] Flutter SDK installed (run `flutter doctor` to verify)
- [ ] Android Studio or Xcode installed (for mobile development)
- [ ] Firebase account created
- [ ] Cloudinary account created

### Fonts
- [ ] Downloaded Syne-Regular.ttf
- [ ] Downloaded Syne-Medium.ttf
- [ ] Downloaded Syne-Bold.ttf
- [ ] Downloaded DMSans-Regular.ttf
- [ ] Downloaded DMSans-Medium.ttf
- [ ] All fonts placed in `assets/fonts/` directory

### Firebase Configuration
- [ ] Firebase project created
- [ ] Phone authentication enabled in Firebase Console
- [ ] Firestore database created
- [ ] Android app registered (if building for Android)
- [ ] `google-services.json` placed in `android/app/`
- [ ] iOS app registered (if building for iOS)
- [ ] `GoogleService-Info.plist` placed in `ios/Runner/`
- [ ] Web app registered (if building for Web)
- [ ] `flutterfire configure` command executed
- [ ] `firebase_options.dart` generated with correct config
- [ ] Firestore security rules deployed

### Cloudinary Configuration
- [ ] Cloudinary account created
- [ ] Upload preset created with name `chatflow_media`
- [ ] Upload preset set to "Unsigned" mode
- [ ] Cloud name copied from dashboard
- [ ] Cloud name updated in `lib/core/constants/app_constants.dart`

### Android Configuration (if building for Android)
- [ ] `minSdk` set to 21 in `android/app/build.gradle.kts`
- [ ] `multiDexEnabled` set to true
- [ ] Permissions added to `AndroidManifest.xml`
- [ ] FCM meta-data added to `AndroidManifest.xml`
- [ ] SHA-256 fingerprint added to Firebase Console (for auth)

### iOS Configuration (if building for iOS)
- [ ] Usage descriptions added to `Info.plist`
- [ ] APNs configured in Firebase Console (for push notifications)

### Dependencies
- [ ] Ran `flutter pub get` successfully
- [ ] No dependency conflicts

### Testing
- [ ] Ran `flutter doctor` - all checks pass
- [ ] App builds successfully
- [ ] Phone authentication works
- [ ] Can create user profile
- [ ] Can view chat list
- [ ] Can view contacts
- [ ] Images upload to Cloudinary

## 🎯 Quick Commands

After completing the checklist, run:

```bash
# Verify everything is ready
flutter doctor

# Get dependencies
flutter pub get

# Run the app
flutter run
```

## 📝 Configuration File Checklist

Make sure these files exist and are configured:

- [ ] `lib/firebase_options.dart` - Firebase configuration
- [ ] `android/app/google-services.json` - Android Firebase config
- [ ] `ios/Runner/GoogleService-Info.plist` - iOS Firebase config
- [ ] `lib/core/constants/app_constants.dart` - Cloudinary cloud name set
- [ ] `assets/fonts/Syne-Regular.ttf`
- [ ] `assets/fonts/Syne-Medium.ttf`
- [ ] `assets/fonts/Syne-Bold.ttf`
- [ ] `assets/fonts/DMSans-Regular.ttf`
- [ ] `assets/fonts/DMSans-Medium.ttf`

## 🚨 Before First Run

Triple-check these critical items:

1. ✅ **Firebase Phone Auth is ENABLED** in Firebase Console
2. ✅ **Firestore database is CREATED** (test mode is fine initially)
3. ✅ **Cloudinary upload preset is UNSIGNED** (very important!)
4. ✅ **All fonts are downloaded** and placed correctly
5. ✅ **Firebase config files are in correct locations**

## 📱 First Test Run

When you run the app for the first time:

1. You should see the phone input screen
2. Enter a valid phone number
3. Receive SMS with OTP code
4. Enter OTP code
5. Setup your profile
6. See empty chat list

If any step fails, refer to the troubleshooting section in `SETUP_GUIDE.md`.

## 🎉 Success Criteria

Your setup is complete when:

- ✅ App launches without errors
- ✅ You can sign in with phone number
- ✅ You can complete profile setup
- ✅ You can upload a profile picture
- ✅ You reach the chat list screen
- ✅ You can navigate to new chat screen
- ✅ Contacts load (if you've granted permission)

---

**Need Help?**
- See `SETUP_GUIDE.md` for detailed instructions
- See `README.md` for project overview
- See `md.md` for complete specifications
