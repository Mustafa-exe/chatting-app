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
  static const String messageTypeFile = 'file';
}
