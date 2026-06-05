import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_list_tile.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final chatsAsync = ref.watch(chatsStreamProvider(currentUser.uid));

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MESSAGES',
                          style: AppTheme.label.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        chatsAsync.when(
                          data: (chats) {
                            final unreadCount = chats.where((chat) {
                              return chat.getUnreadCount(currentUser.uid) > 0;
                            }).length;

                            if (unreadCount > 0) {
                              return Text(
                                '$unreadCount new',
                                style: AppTheme.displayLarge.copyWith(
                                  fontSize: 24,
                                  color: AppTheme.accent,
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // TODO: Implement search
                    },
                    icon: Icon(
                      Icons.search,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.push('/new-chat');
                    },
                    icon: Icon(
                      Icons.edit,
                      color: AppTheme.accent,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: AppTheme.textSecondary,
                    ),
                    color: AppTheme.bgSecondary,
                    onSelected: (value) {
                      if (value == 'settings') {
                        context.push('/settings');
                      } else if (value == 'profile') {
                        // Navigate to profile
                      } else if (value == 'friendRequests') {
                        context.push('/friend-requests');
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'friendRequests',
                        child: Row(
                          children: [
                            Icon(Icons.person_add, color: AppTheme.textPrimary, size: 20),
                            const SizedBox(width: 12),
                            Text('Friend Requests', style: TextStyle(color: AppTheme.textPrimary)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'profile',
                        child: Row(
                          children: [
                            Icon(Icons.person, color: AppTheme.textPrimary, size: 20),
                            const SizedBox(width: 12),
                            Text('Profile', style: TextStyle(color: AppTheme.textPrimary)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'settings',
                        child: Row(
                          children: [
                            Icon(Icons.settings, color: AppTheme.textPrimary, size: 20),
                            const SizedBox(width: 12),
                            Text('Settings', style: TextStyle(color: AppTheme.textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: chatsAsync.when(
                data: (chats) {
                  if (chats.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: AppTheme.textHint,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No conversations yet',
                            style: AppTheme.chatListPreview.copyWith(
                              color: AppTheme.textHint,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () {
                              context.push('/new-chat');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accent,
                              foregroundColor: AppTheme.bgPrimary,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: Text(
                              'START CHAT',
                              style: AppTheme.senderName.copyWith(
                                color: AppTheme.bgPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(chatsStreamProvider(currentUser.uid));
                    },
                    color: AppTheme.accent,
                    backgroundColor: AppTheme.bgSecondary,
                    child: ListView.builder(
                      itemCount: chats.length,
                      itemBuilder: (context, index) {
                        final chat = chats[index];
                        return ChatListTile(
                          chat: chat,
                          currentUserId: currentUser.uid,
                          onTap: () {
                            context.push('/chats/${chat.chatId}');
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                  ),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: AppTheme.textHint, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Error loading chats',
                        style: AppTheme.chatListPreview.copyWith(
                          color: AppTheme.textHint,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: AppTheme.timestamp.copyWith(
                          color: AppTheme.textHint,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => ref.invalidate(chatsStreamProvider(currentUser.uid)),
                        child: Text('Retry', style: TextStyle(color: AppTheme.accent)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
