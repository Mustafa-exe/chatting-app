# ChatFlow Deployment Guide

This guide covers deploying ChatFlow to production.

## 📱 Platform Deployment

### Android (APK/AAB)

#### 1. Create a Keystore

```bash
keytool -genkey -v -keystore chatflow-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias chatflow
```

Save the keystore file in a secure location (NOT in the project folder).

#### 2. Configure Gradle

Create `android/key.properties`:

```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=chatflow
storeFile=C:/path/to/chatflow-release-key.jks
```

Update `android/app/build.gradle.kts`:

```kotlin
// Add before android block
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ... existing config ...
    
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
        }
    }
}
```

#### 3. Build Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

#### 4. Build App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

#### 5. Test the APK

```bash
flutter install --release
```

### iOS (IPA)

#### 1. Prerequisites

- macOS computer
- Apple Developer account ($99/year)
- Xcode installed

#### 2. Configure Signing

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "Runner" in the project navigator
3. Go to "Signing & Capabilities"
4. Select your Team
5. Change Bundle Identifier if needed

#### 3. Build Release

```bash
flutter build ios --release
```

#### 4. Archive in Xcode

1. Open `ios/Runner.xcworkspace`
2. Select "Any iOS Device" as target
3. Product → Archive
4. Once complete, click "Distribute App"
5. Choose distribution method (App Store, Ad Hoc, Enterprise)

### Web

#### 1. Build for Web

```bash
flutter build web --release
```

Output: `build/web/`

#### 2. Deploy to Firebase Hosting

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize hosting
firebase init hosting

# Select your Firebase project
# Set public directory to: build/web
# Configure as single-page app: Yes
# Overwrite index.html: No

# Deploy
firebase deploy --only hosting
```

Your app will be live at: `https://your-project-id.web.app`

#### 3. Alternative: Deploy to Netlify

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
netlify deploy --dir=build/web --prod
```

## 🔐 Production Checklist

### Security

- [ ] Update Firestore rules to production mode (remove test mode)
- [ ] Review and test all security rules
- [ ] Enable App Check in Firebase
- [ ] Verify Cloudinary upload preset is unsigned only
- [ ] Remove any debug logs with sensitive data
- [ ] Update `AndroidManifest.xml` to remove `android:usesCleartextTraffic="true"`
- [ ] Enable ProGuard/R8 for Android

### Firebase

- [ ] Switch Firestore to production rules
- [ ] Deploy Firestore rules: `firebase deploy --only firestore:rules`
- [ ] Deploy Cloud Functions: `firebase deploy --only functions`
- [ ] Set up billing alerts in Firebase Console
- [ ] Enable Analytics (optional)
- [ ] Configure App Check for fraud prevention

### Performance

- [ ] Test on low-end devices
- [ ] Test on slow network connections
- [ ] Optimize images before upload
- [ ] Enable caching strategies
- [ ] Monitor Firestore read/write usage

### Testing

- [ ] Test phone authentication flow
- [ ] Test with multiple users
- [ ] Test image upload/download
- [ ] Test push notifications
- [ ] Test on different Android versions
- [ ] Test on different iOS versions
- [ ] Test offline behavior
- [ ] Test app resume/background

### Compliance

- [ ] Add Privacy Policy
- [ ] Add Terms of Service
- [ ] Implement user data deletion
- [ ] Add GDPR compliance (if targeting EU)
- [ ] Add COPPA compliance (if targeting children)

## 📊 Monitoring

### Firebase Console

Monitor these metrics:
- Authentication: Daily active users
- Firestore: Read/write operations
- Storage: Bandwidth usage
- Cloud Functions: Invocations and errors
- Crashlytics: Crash reports (if enabled)

### Cloudinary Dashboard

Monitor:
- Storage usage
- Bandwidth usage
- Transformations

### Set Up Alerts

1. **Firebase Budget Alerts**
   - Set up billing alerts at 50%, 80%, 90% of free tier limits

2. **Cloudinary Alerts**
   - Monitor approaching storage limits

## 🚀 Deployment Scripts

Create `scripts/deploy.sh`:

```bash
#!/bin/bash

echo "Building ChatFlow for production..."

# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Build Android
echo "Building Android APK..."
flutter build apk --release

# Build Android App Bundle
echo "Building Android App Bundle..."
flutter build appbundle --release

# Build Web
echo "Building Web..."
flutter build web --release

# Deploy Web to Firebase
echo "Deploying to Firebase Hosting..."
firebase deploy --only hosting

# Deploy Cloud Functions
echo "Deploying Cloud Functions..."
firebase deploy --only functions

# Deploy Firestore Rules
echo "Deploying Firestore Rules..."
firebase deploy --only firestore:rules

echo "Deployment complete!"
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
echo "AAB: build/app/outputs/bundle/release/app-release.aab"
echo "Web: https://your-project-id.web.app"
```

## 📱 App Store Submission

### Google Play Store

1. **Create a Play Console Account** ($25 one-time fee)

2. **Prepare Store Listing**
   - App name: ChatFlow
   - Short description (80 chars)
   - Full description
   - Screenshots (at least 2)
   - Feature graphic (1024x500)
   - App icon

3. **Upload App Bundle**
   - Go to "Production" → "Create new release"
   - Upload `app-release.aab`
   - Fill release notes
   - Submit for review

4. **Review Process**
   - Typically takes 1-3 days
   - May require privacy policy URL

### Apple App Store

1. **Create App Store Connect Account** ($99/year)

2. **Create App Record**
   - Bundle ID: com.chatflow.app
   - App name: ChatFlow
   - Category: Social Networking

3. **Prepare Metadata**
   - Description
   - Keywords
   - Screenshots (required sizes for different devices)
   - App preview video (optional)
   - Privacy policy URL

4. **Upload Build**
   - Use Xcode or Transporter app
   - Upload .ipa file

5. **Submit for Review**
   - Fill all required information
   - Submit for review
   - Typically takes 1-2 days

## 🔄 CI/CD (Optional)

### GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy ChatFlow

on:
  push:
    branches: [ main ]

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-java@v2
        with:
          distribution: 'zulu'
          java-version: '11'
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
      - run: flutter pub get
      - run: flutter build apk --release
      
  build-web:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build web --release
      - uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: '${{ secrets.GITHUB_TOKEN }}'
          firebaseServiceAccount: '${{ secrets.FIREBASE_SERVICE_ACCOUNT }}'
          channelId: live
          projectId: your-project-id
```

## 📝 Version Management

### Update Version

In `pubspec.yaml`:

```yaml
version: 1.0.1+2  # version_name+build_number
```

- First number (1.0.1): User-facing version
- Second number (+2): Build number (increment for each build)

### Changelog

Maintain `CHANGELOG.md`:

```markdown
# Changelog

## [1.0.1] - 2024-01-15
### Added
- Image sharing in chats
- Online status indicators

### Fixed
- Message timestamp display
- Avatar loading issues
```

## 🐛 Production Issues

### Common Issues

1. **"App not installed" on Android**
   - Check if debug version is already installed
   - Uninstall debug version first

2. **"Cannot verify app developer" on iOS**
   - Device needs to trust the developer certificate
   - Settings → General → Device Management

3. **Images not uploading in production**
   - Verify Cloudinary credentials
   - Check network permissions
   - Check SSL certificate validity

4. **Push notifications not working**
   - Verify FCM setup
   - Check device notification permissions
   - Verify Cloud Function is deployed

### Debug Production Issues

```bash
# Check logs on connected device
flutter logs

# Android specific logs
adb logcat | grep Flutter

# iOS specific logs (Xcode)
# View in Xcode → Window → Devices and Simulators
```

## 📈 Post-Launch

### Week 1
- Monitor crash reports daily
- Check user reviews
- Monitor Firebase quotas
- Fix critical bugs immediately

### Month 1
- Analyze user engagement
- Collect feedback
- Plan feature updates
- Optimize based on usage patterns

## 🔗 Useful Resources

- [Flutter Deployment Docs](https://docs.flutter.dev/deployment)
- [Firebase Deployment](https://firebase.google.com/docs/cli)
- [Play Store Console](https://play.google.com/console)
- [App Store Connect](https://appstoreconnect.apple.com)

---

**Ready to deploy!** Follow the checklist above and launch ChatFlow to the world. 🚀
