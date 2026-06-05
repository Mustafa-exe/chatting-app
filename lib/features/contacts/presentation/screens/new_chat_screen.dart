import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/contacts_provider.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class NewChatScreen extends ConsumerWidget {
  const NewChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(registeredContactsProvider);
    final currentUser = FirebaseAuth.instance.currentUser;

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
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'NEW MESSAGE',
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.bgTertiary,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.borderStrong,
                    width: 1,
                  ),
                ),
              ),
              child: TextField(
                style: AppTheme.messageText,
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: AppTheme.textHint),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8),
            child: Text(
              'ON CHATFLOW',
              style: AppTheme.label.copyWith(
                color: AppTheme.textHint,
              ),
            ),
          ),
          Expanded(
            child: contactsAsync.when(
              data: (contacts) {
                if (contacts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: AppTheme.textHint,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No other users yet',
                          style: AppTheme.chatListPreview.copyWith(
                            color: AppTheme.textHint,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Invite friends to join ChatFlow',
                          style: AppTheme.chatListPreview.copyWith(
                            color: AppTheme.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return InkWell(
                      onTap: () async {
                        try {
                          if (currentUser == null) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please log in first'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                            return;
                          }

                          // Show loading indicator
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                                ),
                              ),
                            );
                          }

                          // Create or get chat
                          final chatRepo = ref.read(chatRepositoryProvider);
                          final authRepo = ref.read(authRepositoryProvider);
                          final currentUserData =
                              await authRepo.getUserData(currentUser.uid);

                          if (currentUserData == null) {
                            if (context.mounted) {
                              Navigator.pop(context); // Close loading
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not load your profile'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                            return;
                          }

                          final chatId = await chatRepo.createOrGetChat(
                            currentUser.uid,
                            contact.uid,
                            contact,
                            currentUserData,
                          );

                          if (context.mounted) {
                            Navigator.pop(context); // Close loading
                            context.go('/chats/$chatId');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.of(context).pop(); // Close loading if open
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${e.toString()}'),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 5),
                              ),
                            );
                          }
                        }
                      },
                      splashColor: AppTheme.accent.withOpacity(0.08),
                      highlightColor: AppTheme.accent.withOpacity(0.04),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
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
                              radius: 28,
                              backgroundColor: AppTheme.bgTertiary,
                              backgroundImage: contact.photoUrl.isNotEmpty
                                  ? NetworkImage(contact.photoUrl)
                                  : null,
                              child: contact.photoUrl.isEmpty
                                  ? Text(
                                      contact.displayName[0].toUpperCase(),
                                      style: AppTheme.senderName.copyWith(
                                        fontSize: 20,
                                        color: AppTheme.textPrimary,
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
                                    contact.displayName,
                                    style: AppTheme.chatListName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    contact.phoneNumber, // This now contains email
                                    style: AppTheme.chatListPreview,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                ),
              ),
              error: (error, stack) => Center(
                child: Text(
                  'Error loading contacts',
                  style: AppTheme.chatListPreview.copyWith(
                    color: AppTheme.textHint,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
