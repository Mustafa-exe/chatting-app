import 'dart:typed_data' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../../../media/data/repositories/cloudinary_repository.dart';
import 'dart:io' show File;

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _aboutController = TextEditingController(text: 'Available');
  final _formKey = GlobalKey<FormState>();
  XFile? _imageFile; // Changed to XFile for web compatibility
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile; // Store XFile directly
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _handleGetStarted() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No user found');
      }

      String photoUrl = '';

      // Upload avatar if selected
      if (_imageFile != null) {
        final cloudinaryRepo = ref.read(cloudinaryRepositoryProvider);
        photoUrl = await cloudinaryRepo.uploadAvatar(_imageFile!, user.uid);
      }

      // Create user document
      final authController = ref.read(authControllerProvider);
      await authController.createUserProfile(
        uid: user.uid,
        email: user.email ?? '',
        displayName: _nameController.text.trim(),
        photoUrl: photoUrl,
        about: _aboutController.text.trim(),
      );

      if (mounted) {
        context.go('/chats');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.accent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                Text(
                  'Profile setup',
                  style: AppTheme.displayLarge,
                ),
                const SizedBox(height: 40),
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.bgTertiary,
                        border: Border.all(
                          color: AppTheme.accent,
                          width: 2,
                        ),
                      ),
                      child: _imageFile != null
                          ? ClipOval(
                              child: kIsWeb
                                  ? FutureBuilder<Uint8List>(
                                      future: _imageFile!.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          return Image.memory(
                                            snapshot.data!,
                                            fit: BoxFit.cover,
                                          );
                                        }
                                        return const CircularProgressIndicator();
                                      },
                                    )
                                  : Image.file(
                                      File(_imageFile!.path),
                                      fit: BoxFit.cover,
                                    ),
                            )
                          : Icon(
                              Icons.add_a_photo,
                              color: AppTheme.textSecondary,
                              size: 40,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.bgTertiary,
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.borderStrong,
                        width: 1,
                      ),
                    ),
                  ),
                  child: TextFormField(
                    controller: _nameController,
                    style: AppTheme.messageText,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: AppTheme.textHint),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                    validator: Validators.validateName,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.bgTertiary,
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.borderStrong,
                        width: 1,
                      ),
                    ),
                  ),
                  child: TextFormField(
                    controller: _aboutController,
                    style: AppTheme.messageText,
                    decoration: InputDecoration(
                      labelText: 'About',
                      labelStyle: TextStyle(color: AppTheme.textHint),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleGetStarted,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: AppTheme.bgPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.bgPrimary,
                              ),
                            ),
                          )
                        : Text(
                            'GET STARTED →',
                            style: AppTheme.senderName.copyWith(
                              color: AppTheme.bgPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
