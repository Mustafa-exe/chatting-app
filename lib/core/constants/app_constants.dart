class AppConstants {
  // App
  static const String appName = 'ChatFlow';

  // Cloudinary — fill after creating account at cloudinary.com
  static const String cloudinaryCloudName = 'dtvfiesku';
  static const String cloudinaryUploadPreset = 'chatflow_media'; // For images
  static const String cloudinaryFilesPreset = 'chatflow_files'; // For files/PDFs
  static const String cloudinaryBaseUrl = 'https://api.cloudinary.com/v1_1';

  // Cloudinary folder structure
  static String imageFolder(String uid) => 'chatflow/$uid/images';
  static String avatarFolder(String uid) => 'chatflow/$uid/avatar';
  static String filesFolder(String uid) => 'chatflow/$uid/files';

  // Limits
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int compressQuality = 80;
  static const int maxImageWidth = 1080;

  // Timeouts
  static const Duration otpTimeout = Duration(seconds: 60);
  static const Duration contactsCacheTtl = Duration(hours: 24);
}
