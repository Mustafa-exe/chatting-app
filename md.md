# ChatFlow — Master Build Prompt
> Paste this entire file into Cursor Agent, Claude, or any AI coding tool. It will scaffold the complete app from scratch.

---

## What You Are Building

A cross-platform messaging app called **ChatFlow** that runs on iOS, Android, and Web from a single Flutter codebase. Firebase handles auth, database, and push notifications. Cloudinary handles all media uploads. Everything stays within free tiers.

**App name:** ChatFlow  
**Package name:** `com.chatflow.app`  
**Flutter version:** Latest stable  

---

## Tech Stack

| Layer | Technology | Why |
|---|---|---|
| UI + Logic | Flutter (Dart) | One codebase → iOS, Android, Web |
| Auth | Firebase Auth (Phone OTP) | Free, production-grade |
| Database | Cloud Firestore | Real-time, free tier generous |
| Push | Firebase Cloud Messaging | Free unlimited |
| Media | Cloudinary (unsigned upload) | 25GB free, no backend needed |
| State | Riverpod (flutter_riverpod) | Modern, composable |
| Navigation | Go Router | Deep link support for notifications |
| Local cache | shared_preferences | Contacts cache |

---

## Free Tier Limits — Stay Within These

- **Firestore:** 1GB storage · 50k reads/day · 20k writes/day
- **Firebase Auth:** Unlimited
- **FCM:** Free unlimited push
- **Cloudinary:** 25GB storage · 25GB bandwidth/month · unsigned uploads
- **Firebase Functions:** 2M invocations/month (for FCM trigger)

---

## pubspec.yaml — Generate This First

```yaml
name: chatflow
description: A slick cross-platform messaging app
publish_to: none
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # Firebase
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
  firebase_messaging: ^15.0.0
  firebase_storage: ^12.0.0

  # State management
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0

  # Navigation
  go_router: ^13.0.0

  # Media
  image_picker: ^1.1.0
  flutter_image_compress: ^2.2.0
  cached_network_image: ^3.3.0
  photo_view: ^0.15.0

  # Notifications
  flutter_local_notifications: ^17.0.0

  # Contacts
  flutter_contacts: ^1.1.7

  # UI helpers
  country_code_picker: ^3.0.0
  intl: ^0.19.0
  shimmer: ^3.0.0
  permission_handler: ^11.3.0

  # Storage
  shared_preferences: ^2.2.0

  # HTTP (for Cloudinary)
  http: ^1.2.0
  http_parser: ^4.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.0
  riverpod_generator: ^2.3.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/fonts/
  fonts:
    - family: Syne
      fonts:
        - asset: assets/fonts/Syne-Regular.ttf
        - asset: assets/fonts/Syne-Medium.ttf
          weight: 500
        - asset: assets/fonts/Syne-Bold.ttf
          weight: 700
    - family: DMSans
      fonts:
        - asset: assets/fonts/DMSans-Regular.ttf
        - asset: assets/fonts/DMSans-Medium.ttf
          weight: 500
```

---

## Project Structure — Generate All Files

```
lib/
├── main.dart
├── firebase_options.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── firebase_constants.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── router/
│   │   └── app_router.dart
│   └── utils/
│       ├── date_formatter.dart
│       └── validators.dart
│
└── features/
    ├── auth/
    │   ├── data/
    │   │   └── repositories/auth_repository.dart
    │   └── presentation/
    │       ├── screens/
    │       │   ├── phone_input_screen.dart
    │       │   ├── otp_screen.dart
    │       │   └── profile_setup_screen.dart
    │       └── providers/auth_provider.dart
    │
    ├── chat/
    │   ├── data/
    │   │   ├── models/
    │   │   │   ├── message_model.dart
    │   │   │   └── chat_model.dart
    │   │   └── repositories/chat_repository.dart
    │   └── presentation/
    │       ├── screens/
    │       │   ├── chat_list_screen.dart
    │       │   └── chat_screen.dart
    │       ├── widgets/
    │       │   ├── message_bubble.dart
    │       │   ├── chat_input_bar.dart
    │       │   ├── chat_list_tile.dart
    │       │   └── date_divider.dart
    │       └── providers/chat_provider.dart
    │
    ├── contacts/
    │   ├── data/
    │   │   ├── models/user_model.dart
    │   │   └── repositories/
    │   │       ├── user_repository.dart
    │   │       └── contacts_repository.dart
    │   └── presentation/
    │       ├── screens/new_chat_screen.dart
    │       └── providers/contacts_provider.dart
    │
    └── media/
        ├── data/
        │   └── repositories/cloudinary_repository.dart
        └── presentation/
            ├── widgets/
            │   └── image_message_widget.dart
            └── screens/image_viewer_screen.dart
```

---

## Design System — This Is The Soul of The App

This is the most important section. The UI must feel like nothing else on the market — not WhatsApp, not Telegram, not iMessage. It draws from **editorial print design** and **brutalist typography** fused with a dark, almost cinematic aesthetic. Think: a luxury magazine that became a chat app.

### Visual Identity

**Aesthetic direction:** Dark editorial brutalism. Heavy type. Extreme contrast. Surgical spacing. No gradients, no blur, no glassmorphism, no rounded-everything. Raw but refined.

**The one thing users will remember:** The typography. Message sender names render in a large, condensed display font. The chat list feels like a newspaper column — not a list of contacts.

### Color Palette

```dart
// In app_theme.dart — use these EXACT values

// Backgrounds
static const Color bgPrimary    = Color(0xFF0A0A0A);  // near-black canvas
static const Color bgSecondary  = Color(0xFF141414);  // card/surface
static const Color bgTertiary   = Color(0xFF1E1E1E);  // input fields, chips

// Sent bubble
static const Color bubbleSent   = Color(0xFF1A1A2E);  // deep navy-black
static const Color bubbleRecv   = Color(0xFF161616);  // pure dark

// Accent — ONE accent color, used sparingly
static const Color accent       = Color(0xFFE8FF47);  // electric lime-yellow
static const Color accentDim    = Color(0xFF3D4400);  // accent at 20% for backgrounds

// Text
static const Color textPrimary  = Color(0xFFF5F5F0);  // warm white
static const Color textSecondary= Color(0xFF8A8A82);  // muted
static const Color textHint     = Color(0xFF4A4A45);  // placeholder

// Ticks / status
static const Color tickSent     = Color(0xFF8A8A82);  // single tick
static const Color tickRead     = Color(0xFFE8FF47);  // double blue tick — use accent
static const Color onlineGreen  = Color(0xFF4ADE80);  // online indicator

// Borders — used like a design element, not a utility
static const Color borderStrong = Color(0xFF2E2E2E);
static const Color borderSubtle = Color(0xFF1A1A1A);
```

### Typography

```dart
// Download and bundle these fonts from Google Fonts:
// - Syne (display, headers, sender names) — condensed, editorial
// - DM Sans (body, messages, UI text) — clean, readable

static const TextStyle displayLarge = TextStyle(
  fontFamily: 'Syne',
  fontSize: 32,
  fontWeight: FontWeight.w700,
  color: textPrimary,
  letterSpacing: -1.5,
  height: 1.0,
);

static const TextStyle senderName = TextStyle(
  fontFamily: 'Syne',
  fontSize: 13,
  fontWeight: FontWeight.w700,
  color: accent,
  letterSpacing: 0.5,
);

static const TextStyle messageText = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 15,
  fontWeight: FontWeight.w400,
  color: textPrimary,
  height: 1.45,
);

static const TextStyle timestamp = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 11,
  fontWeight: FontWeight.w400,
  color: textSecondary,
  letterSpacing: 0.3,
);

static const TextStyle chatListName = TextStyle(
  fontFamily: 'Syne',
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: textPrimary,
  letterSpacing: -0.3,
);

static const TextStyle chatListPreview = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 13,
  fontWeight: FontWeight.w400,
  color: textSecondary,
  height: 1.3,
);

static const TextStyle label = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 11,
  fontWeight: FontWeight.w500,
  color: textSecondary,
  letterSpacing: 1.2,
);
```

### Shape & Spacing Rules

```
NO: rounded corners everywhere, card shadows, gradients, blur effects
YES: sharp corners on most elements, 2px border accents, raw geometry

Message bubbles:    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(sent ? 16 : 2),   // tail effect
                      bottomRight: Radius.circular(sent ? 2 : 16),  // tail effect
                    )

Input field:        borderRadius: BorderRadius.zero  // sharp rectangle
                    border: Border(bottom: BorderSide(color: borderStrong, width: 1))

Avatar:             CircleAvatar with 2px accent-colored border when online
                    Fallback: initials in Syne font on bgTertiary

Chat list tile:     No Card widget. Raw Container with bottom border only.
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14)
                    borderBottom: 1px borderSubtle

Unread badge:       accent background, bgPrimary text, sharp rect with radius 4
                    minWidth: 20, height: 20

AppBar:             Completely custom. No default Flutter AppBar.
                    Transparent background, content starts from top safe area.
                    Title: Syne Bold, left-aligned.
```

### Signature UI Details

```
1. Chat list header:
   - "MESSAGES" label in small caps (DMSans, 11px, 1.2 letter-spacing, textSecondary)
   - Large Syne count of unread chats underneath if any: "3 new" in accent color
   - Search icon top-right, compose icon top-right — NO floating action button

2. Chat screen app bar:
   - Avatar left, contact name in Syne Medium, status in DMSans below
   - Right side: only one icon (more options). Keep it minimal.
   - A 1px accent-colored bottom border on the app bar separating it from chat

3. Date dividers between messages:
   - NOT a pill chip. Instead: two horizontal lines left and right of centered text.
   - "TODAY" / "YESTERDAY" / "MON 12 JAN" — all caps, DMSans, 10px, textHint color

4. Message timestamp + ticks:
   - Rendered INSIDE the bubble, bottom-right
   - Ticks use custom SVG-style icons drawn with CustomPainter (single ✓, double ✓✓)
   - Accent colored when read

5. Input bar:
   - Full-width, sits at bottom with no rounded card container
   - Top border: 1px borderStrong (acts as a visual shelf)
   - Mic icon morphs to send arrow when text is entered (AnimatedSwitcher)
   - Attachment icon: paperclip, accent colored on press
   - Zero border radius on the text field itself

6. Online presence dot:
   - 8px circle, onlineGreen, positioned bottom-right of avatar
   - Animated pulse (scale 1.0 → 1.4 → 1.0, opacity 1 → 0, 2s loop)

7. Image messages:
   - Full-width within bubble max constraints
   - Sharp corners matching the bubble corner rules
   - Shimmer loading placeholder in bgTertiary
   - Tap → full-screen black background photo viewer
```

---

## Firestore Data Structure

```
users/{uid}
  uid: String
  phoneNumber: String
  displayName: String
  photoUrl: String          // Cloudinary URL or ""
  about: String             // default: "Available"
  lastSeen: Timestamp
  isOnline: Boolean
  createdAt: Timestamp
  fcmToken: String

chats/{chatId}
  chatId: String
  participants: [uid1, uid2]
  participantNames: { uid1: "Name", uid2: "Name" }
  participantPhotos: { uid1: "url", uid2: "url" }
  lastMessage: String
  lastMessageTime: Timestamp
  lastMessageSenderId: String
  unreadCount: { uid1: 0, uid2: 0 }
  createdAt: Timestamp

chats/{chatId}/messages/{messageId}
  messageId: String
  senderId: String
  type: "text" | "image"
  content: String           // text or Cloudinary URL
  timestamp: Timestamp
  isRead: Boolean
  readAt: Timestamp | null
```

---

## Firestore Security Rules

```javascript
// firestore.rules — deploy with: firebase deploy --only firestore:rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    match /chats/{chatId} {
      allow read, write: if request.auth != null
        && request.auth.uid in resource.data.participants;

      allow create: if request.auth != null
        && request.auth.uid in request.resource.data.participants;

      match /messages/{messageId} {
        allow read: if request.auth != null
          && request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
        allow create: if request.auth != null
          && request.auth.uid == request.resource.data.senderId
          && request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
        allow update: if request.auth != null
          && request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants
          && request.resource.data.keys().hasOnly(['isRead', 'readAt']);
      }
    }
  }
}
```

---

## Feature 1 — Firebase Phone Auth

Implement complete phone OTP authentication.

**phone_input_screen.dart:**
- Full dark background, Syne "Enter your number" header (32px, bold)
- Country code picker + phone number field (sharp rectangle input, no border radius)
- "CONTINUE →" button: full width, accent yellow background, bgPrimary text, Syne Bold, sharp corners (radius 0)
- Validate: minimum 7 digits, show inline error in accent color below field
- Call `FirebaseAuth.instance.verifyPhoneNumber()`
- Show loading state on button (CircularProgressIndicator in accent color)

**otp_screen.dart:**
- "Check your messages" header in Syne
- Phone number displayed below in textSecondary
- 6 individual digit boxes: 48×56px, bgTertiary background, 1px borderStrong border, accent border when focused
- Auto-advance cursor on each digit entered
- Auto-submit when 6 digits complete
- Countdown timer "Resend in 0:45" — resend activates after 60 seconds
- Error: shake animation on wrong OTP using AnimationController

**profile_setup_screen.dart** (shown once after first OTP success):
- Avatar upload circle: tap to pick from gallery → compress → upload to Cloudinary → show uploaded photo
- Name text field (same sharp style)
- "About" field with default "Available"
- "GET STARTED →" button

**auth_repository.dart:**
```dart
// Methods to implement:
Future<void> verifyPhone(String phoneNumber, Function(String) onCodeSent, Function(FirebaseAuthException) onError)
Future<UserCredential> verifyOTP(String verificationId, String smsCode)
Future<void> createUserDocument(User user)
Future<void> updateFCMToken(String uid)
Stream<User?> get authStateChanges
Future<void> signOut()
```

---

## Feature 2 — Real-time Chat

**chat_repository.dart:**
```dart
// Methods:
Stream<List<ChatModel>> getChats(String uid)
Stream<List<MessageModel>> getMessages(String chatId)
Future<String> sendMessage(String chatId, String senderId, String content, String type)
Future<void> markMessagesAsRead(String chatId, String currentUserId)
Future<String> createOrGetChat(String uid1, String uid2, UserModel otherUser)
Future<void> updateTypingStatus(String chatId, String uid, bool isTyping)
```

**chat_list_screen.dart:**
- Custom app bar (no Flutter AppBar) — see Design System signature details above
- ListView of ChatListTile widgets
- Pull-to-refresh (RefreshIndicator with accent color)
- Tap tile → navigate to `/chat/:chatId`
- Search icon in header → expand search bar inline (AnimatedContainer)

**chat_screen.dart:**
- Messages grouped by date with date dividers
- Auto-scroll to bottom on new message (ScrollController)
- When screen opens: call `markMessagesAsRead()`
- Show "typing..." indicator (animated 3-dot pulse) when other user is typing
- Long press message → context menu (copy, delete) — use a custom OverlayEntry, not showDialog

**message_bubble.dart:**
- CustomPainter for the bubble shape (NOT BoxDecoration — use CustomPaint for the tail shape)
- Sent bubbles: right-aligned, bubbleSent color, tail bottom-right
- Received bubbles: left-aligned, bubbleRecv color, tail bottom-left
- Image bubbles: show CachedNetworkImage with shimmer placeholder
- Timestamp + ticks row inside bubble: Row with MainAxisAlignment.end
- Ticks: custom Widget using CustomPainter — draw tick marks as paths, not using icon fonts

---

## Feature 3 — Cloudinary Image Upload

**cloudinary_repository.dart:**

```dart
// Config — user fills these in app_constants.dart
static const String cloudName = 'YOUR_CLOUD_NAME';
static const String uploadPreset = 'chatflow_media';  // unsigned preset

// Methods:
Future<String> uploadImage(
  File file,
  String folder,  // e.g. "chatflow/uid123/images"
  Function(double progress) onProgress,
)

// Implementation:
// 1. Compress with flutter_image_compress: quality 80, maxWidth 1080
// 2. POST multipart to: https://api.cloudinary.com/v1_1/$cloudName/image/upload
// 3. Fields: file, upload_preset, folder, resource_type: "image"
// 4. Parse response JSON → return secure_url
// 5. Emit progress via onProgress callback using http.ByteStream

Future<String> uploadAvatar(File file, String uid)
// → uploads to "chatflow/$uid/avatar", returns secure_url
// → also update Firestore users/$uid.photoUrl
```

**chat_input_bar.dart:**
- Attachment icon → `ImagePicker().pickImage(source: ImageSource.gallery)`
- Show selected image preview in a small container above the input bar (140px height strip)
- "×" to cancel the image
- On send: upload to Cloudinary with progress bar overlay on preview
- Send as message type "image" with content = Cloudinary URL

---

## Feature 4 — Contacts Discovery

**contacts_repository.dart:**
```dart
// 1. Request contacts permission using permission_handler
// 2. Read device contacts using flutter_contacts
// 3. Extract all phone numbers, normalize to E.164 format
// 4. Cache normalized numbers in SharedPreferences (key: "cached_contacts", ttl: 24h)
// 5. Query Firestore in batches of 10 (Firestore `whereIn` limit)
//    users.where('phoneNumber', whereIn: batch)
// 6. Return List<UserModel> of registered users

Future<List<UserModel>> getRegisteredContacts()
Future<void> refreshContacts()
```

**new_chat_screen.dart:**
- Header: "NEW MESSAGE" in Syne
- Search bar at top (same sharp style as input)
- Section header "ON CHATFLOW" — small caps label style
- List of registered contacts with avatar + name + about
- Tap → `createOrGetChat()` → navigate to chat screen

---

## Feature 5 — Online Presence

In `main.dart` or a dedicated `PresenceService`, use `WidgetsBindingObserver`:

```dart
// AppLifecycleState.resumed  → set isOnline: true, update fcmToken
// AppLifecycleState.paused   → set isOnline: false, lastSeen: Timestamp.now()
// AppLifecycleState.detached → set isOnline: false, lastSeen: Timestamp.now()

// In ChatScreen app bar subtitle:
// if isOnline → "online"
// else → "last seen ${DateFormatter.formatLastSeen(lastSeen)}"
```

---

## Feature 6 — Push Notifications (FCM)

**Flutter side — notification_service.dart:**

```dart
// 1. Request permission (iOS: explicit, Android 13+: POST_NOTIFICATIONS)
// 2. Get FCM token → save to Firestore users/{uid}.fcmToken
// 3. Listen to onTokenRefresh → update Firestore
// 4. Foreground: FirebaseMessaging.onMessage → show flutter_local_notifications banner
// 5. Background tap: FirebaseMessaging.onMessageOpenedApp → navigate to chat/:chatId
// 6. Terminated tap: getInitialMessage() on startup → navigate to chat/:chatId

// Notification payload format:
// title: sender's displayName
// body: message text (max 100 chars) OR "📷 Photo"
// data: { chatId: "...", senderId: "..." }
```

**Firebase Cloud Function — functions/index.js:**

```javascript
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.onNewMessage = onDocumentCreated('chats/{chatId}/messages/{messageId}', async (event) => {
  const message = event.data.data();
  const chatId = event.params.chatId;

  // Get chat to find recipient
  const chatDoc = await getFirestore().doc(`chats/${chatId}`).get();
  const chat = chatDoc.data();
  const recipientUid = chat.participants.find(uid => uid !== message.senderId);

  // Get recipient FCM token
  const recipientDoc = await getFirestore().doc(`users/${recipientUid}`).get();
  const recipient = recipientDoc.data();

  if (!recipient.fcmToken || recipient.isOnline) return; // Skip if online

  // Get sender name
  const senderDoc = await getFirestore().doc(`users/${message.senderId}`).get();
  const senderName = senderDoc.data().displayName;

  // Build notification body
  const body = message.type === 'image'
    ? '📷 Photo'
    : message.content.substring(0, 100);

  // Send FCM
  try {
    await getMessaging().send({
      token: recipient.fcmToken,
      notification: { title: senderName, body },
      data: { chatId, senderId: message.senderId },
      android: { priority: 'high', notification: { channelId: 'messages' } },
      apns: { payload: { aps: { sound: 'default', badge: 1 } } },
    });
  } catch (e) {
    if (e.code === 'messaging/registration-token-not-registered') {
      // Stale token — remove it
      await getFirestore().doc(`users/${recipientUid}`).update({ fcmToken: '' });
    }
  }
});
```

---

## Feature 7 — Navigation (Go Router)

**app_router.dart:**

```dart
// Routes:
// /               → redirect to /auth or /chats based on auth state
// /auth/phone     → PhoneInputScreen
// /auth/otp       → OtpScreen
// /auth/profile   → ProfileSetupScreen
// /chats          → ChatListScreen
// /chats/:chatId  → ChatScreen
// /new-chat       → NewChatScreen
// /image-viewer   → ImageViewerScreen

// Auth guard:
// Use ref.watch(authStateProvider) in redirect callback
// If user is null → redirect to /auth/phone
// If user exists but no displayName → redirect to /auth/profile
// If user exists with profile → allow through
```

---

## Animations — Implement All of These

```dart
// 1. Message appear animation
//    → SlideTransition (offset: Tween(begin: Offset(sent ? 0.3 : -0.3, 0.1), end: Offset.zero))
//    → FadeTransition (opacity: 0 → 1)
//    → Duration: 200ms, Curves.easeOut
//    → Trigger: AnimationController in message bubble, auto-start on build

// 2. Send button morph (mic → send arrow)
//    → AnimatedSwitcher with ScaleTransition
//    → Duration: 150ms

// 3. Online dot pulse
//    → Repeat AnimationController: scale 1.0 → 1.5, opacity 1.0 → 0.0
//    → Duration: 2000ms, Curves.easeOut

// 4. OTP wrong code shake
//    → AnimationController with sine wave: sin(value * pi * 8) * 12px x-offset
//    → Duration: 500ms, triggered on auth error

// 5. Chat list tile press
//    → InkWell with custom splash color: accent.withOpacity(0.08)
//    → highlight color: accent.withOpacity(0.04)

// 6. Typing indicator (3 dots)
//    → Three Containers, each animating scale 0.6 → 1.0
//    → Staggered: delays of 0ms, 150ms, 300ms
//    → Repeat loop

// 7. Unread badge count change
//    → AnimatedSwitcher with ScaleTransition when count changes
```

---

## app_constants.dart — Fill These In

```dart
class AppConstants {
  // App
  static const String appName = 'ChatFlow';

  // Cloudinary — fill after creating account at cloudinary.com
  static const String cloudinaryCloudName = 'YOUR_CLOUD_NAME';
  static const String cloudinaryUploadPreset = 'chatflow_media';
  static const String cloudinaryBaseUrl = 'https://api.cloudinary.com/v1_1';

  // Cloudinary folder structure
  static String imageFolder(String uid) => 'chatflow/$uid/images';
  static String avatarFolder(String uid) => 'chatflow/$uid/avatar';

  // Limits
  static const int maxImageSizeBytes = 5 * 1024 * 1024;  // 5MB
  static const int compressQuality = 80;
  static const int maxImageWidth = 1080;

  // Timeouts
  static const Duration otpTimeout = Duration(seconds: 60);
  static const Duration contactsCacheTtl = Duration(hours: 24);
}
```

---

## firebase_constants.dart — Collection Names

```dart
class FirebaseConstants {
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesSubCollection = 'messages';

  // User fields
  static const String uid = 'uid';
  static const String phoneNumber = 'phoneNumber';
  static const String displayName = 'displayName';
  static const String photoUrl = 'photoUrl';
  static const String about = 'about';
  static const String lastSeen = 'lastSeen';
  static const String isOnline = 'isOnline';
  static const String fcmToken = 'fcmToken';

  // Message types
  static const String messageTypeText = 'text';
  static const String messageTypeImage = 'image';
}
```

---

## Cloudinary Setup (Do This Before Running)

1. Create free account at **cloudinary.com**
2. Go to **Settings → Upload → Upload presets**
3. Click **Add upload preset**
4. Set:
   - Preset name: `chatflow_media`
   - Signing mode: **Unsigned**
   - Folder: `chatflow`
   - Allowed formats: `jpg, jpeg, png, webp, gif`
   - Max file size: `5000000` (5MB)
5. Save preset
6. Copy your **Cloud name** from the dashboard
7. Paste it into `app_constants.dart` → `cloudinaryCloudName`

---

## Flutter Web Setup

In `web/index.html`, add before `</body>`:
```html
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-auth-compat.js"></script>
```

Firebase phone auth on web requires reCAPTCHA. Firebase handles this automatically — do NOT hide or suppress the reCAPTCHA widget. It appears as an invisible badge.

For web-specific handling in `auth_repository.dart`:
```dart
if (kIsWeb) {
  // Firebase automatically uses RecaptchaVerifier on web
  // No extra setup needed beyond the script tags above
}
```

---

## Android Setup

In `android/app/build.gradle`:
```gradle
defaultConfig {
  minSdkVersion 21
  multiDexEnabled true
}
```

In `android/app/src/main/AndroidManifest.xml`, add inside `<application>`:
```xml
<!-- FCM notification channel for Android 8+ -->
<meta-data
  android:name="com.google.firebase.messaging.default_notification_channel_id"
  android:value="messages" />

<!-- Required for phone auth SMS retriever -->
<meta-data
  android:name="com.google.android.gms.version"
  android:value="@integer/google_play_services_version" />
```

Permissions to add inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

---

## iOS Setup

In `ios/Runner/Info.plist`, add:
```xml
<key>NSContactsUsageDescription</key>
<string>ChatFlow needs contacts to show which friends are on the app.</string>
<key>NSCameraUsageDescription</key>
<string>ChatFlow needs camera access to send photos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>ChatFlow needs photo library to send images.</string>
```

---

## How to Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Set up Firebase
# → Create project at console.firebase.google.com
# → Enable Phone Authentication
# → Create Firestore database (start in test mode, then apply security rules above)
# → Register iOS, Android, and Web apps
# → Download google-services.json → android/app/
# → Download GoogleService-Info.plist → ios/Runner/
# → Run: flutterfire configure (generates firebase_options.dart)

# 3. Set up Cloudinary (see Cloudinary Setup section above)

# 4. Run on all platforms
flutter run -d chrome          # web
flutter run -d android         # android
flutter run -d ios             # iOS (requires macOS)

# 5. Deploy Firebase rules and functions
firebase deploy --only firestore:rules
cd functions && npm install && cd ..
firebase deploy --only functions
```

---

## Code Quality Rules

- Every repository method must have try/catch with typed error handling
- All providers use `AsyncNotifier` or `StreamNotifier` — no raw `StateNotifier`
- No hardcoded strings outside of constants files
- Every screen handles 3 states: loading, error, data
- Use `const` constructors everywhere possible
- No `setState` — all state lives in Riverpod providers
- Dark mode only — no light mode needed (the design only works dark)
- All text must respect system font scaling — use `textScaleFactor`-aware sizing

---

## What to Mark as TODO (Not MVP)

```
// TODO: Voice messages (record + send audio)
// TODO: Video calls (requires Agora or WebRTC — not free tier)
// TODO: Voice calls
// TODO: Message reactions
// TODO: Message replies (reply to specific message)
// TODO: Group chats
// TODO: Message deletion
// TODO: End-to-end encryption
// TODO: Story/Status feature
// TODO: Location sharing
```

---

*Generate every file in the project structure section with complete, working Dart code. Start with `pubspec.yaml`, then `main.dart`, then work through features in order: auth → chat → media → contacts → notifications. Do not skip any file. Add detailed inline comments explaining non-obvious logic.*