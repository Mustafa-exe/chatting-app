import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.bgPrimary,
            border: Border(
              bottom: BorderSide(
                color: AppTheme.borderStrong,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    color: AppTheme.textPrimary,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'SETTINGS',
                    style: AppTheme.senderName.copyWith(
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          // User Profile Section
          userAsync.when(
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.borderSubtle,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppTheme.bgTertiary,
                      backgroundImage: user.photoUrl.isNotEmpty
                          ? NetworkImage(user.photoUrl)
                          : null,
                      child: user.photoUrl.isEmpty
                          ? Text(
                              user.displayName[0].toUpperCase(),
                              style: AppTheme.senderName.copyWith(
                                fontSize: 32,
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: AppTheme.chatListName.copyWith(
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.phoneNumber, // This contains email
                            style: AppTheme.chatListPreview,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.about,
                            style: AppTheme.timestamp.copyWith(
                              color: AppTheme.textHint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                ),
              ),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Theme Selector Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.borderSubtle,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      color: AppTheme.textSecondary,
                      size: 24,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Appearance',
                            style: AppTheme.chatListName.copyWith(
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Choose a comforting theme for your eyes',
                            style: AppTheme.chatListPreview.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: AppThemeMode.values.map((mode) {
                    final isSelected = themeMode == mode;
                    
                    // Colors for preview swatches
                    Color bg;
                    Color card;
                    Color accent;
                    String displayName;
                    
                    switch (mode) {
                      case AppThemeMode.midnight:
                        bg = const Color(0xFF0F0E13);
                        card = const Color(0xFF16151E);
                        accent = const Color(0xFF8A95FF);
                        displayName = 'Midnight';
                        break;
                      case AppThemeMode.sepia:
                        bg = const Color(0xFFFAF6EE);
                        card = const Color(0xFFF0EAE1);
                        accent = const Color(0xFF8C6239);
                        displayName = 'Sepia';
                        break;
                      case AppThemeMode.forest:
                        bg = const Color(0xFF0A1311);
                        card = const Color(0xFF10201D);
                        accent = const Color(0xFF72D6C9);
                        displayName = 'Forest';
                        break;
                      case AppThemeMode.lavender:
                        bg = const Color(0xFF15121B);
                        card = const Color(0xFF1C1824);
                        accent = const Color(0xFFCBA6FF);
                        displayName = 'Lavender';
                        break;
                    }

                    return InkWell(
                      onTap: () {
                        ref.read(themeProvider.notifier).setTheme(mode);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? AppTheme.accent.withValues(alpha: 0.08) 
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppTheme.accent : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Theme Preview Circle Swatch
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.borderStrong,
                                  width: 1.5,
                                ),
                              ),
                              child: ClipOval(
                                child: Column(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Container(color: bg),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Row(
                                        children: [
                                          Expanded(child: Container(color: card)),
                                          Expanded(child: Container(color: accent)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              displayName,
                              style: AppTheme.timestamp.copyWith(
                                color: isSelected 
                                    ? AppTheme.textPrimary 
                                    : AppTheme.textSecondary,
                                fontWeight: isSelected 
                                    ? FontWeight.w700 
                                    : FontWeight.w400,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Settings Items
          _buildSettingsItem(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            subtitle: 'Change your name, photo, and about',
            onTap: () {
              // TODO: Navigate to edit profile
            },
          ),
          
          _buildSettingsItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Message and call notifications',
            onTap: () {
              // TODO: Navigate to notifications settings
            },
          ),
          
          _buildSettingsItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            subtitle: 'Block contacts, online status',
            onTap: () {
              // TODO: Navigate to privacy settings
            },
          ),
          
          _buildSettingsItem(
            icon: Icons.help_outline,
            title: 'Help',
            subtitle: 'Help center, contact us',
            onTap: () {
              // TODO: Navigate to help
            },
          ),

          const SizedBox(height: 20),

          // Logout Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  // Show confirmation dialog
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppTheme.bgSecondary,
                      title: Text(
                        'Logout',
                        style: TextStyle(color: AppTheme.textPrimary),
                      ),
                      content: Text(
                        'Are you sure you want to logout?',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            'Logout',
                            style: TextStyle(color: AppTheme.accent),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true && context.mounted) {
                    try {
                      await ref.read(authNotifierProvider.notifier).signOut();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error logging out: ${e.toString()}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade900,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // App Info
          Center(
            child: Column(
              children: [
                Text(
                  'ChatFlow',
                  style: AppTheme.label.copyWith(
                    color: AppTheme.textHint,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: AppTheme.timestamp.copyWith(
                    color: AppTheme.textHint,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppTheme.borderSubtle,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppTheme.textSecondary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.chatListName.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.chatListPreview.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
