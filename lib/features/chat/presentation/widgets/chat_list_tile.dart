import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/models/chat_model.dart';

class ChatListTile extends StatelessWidget {
  final ChatModel chat;
  final String currentUserId;
  final VoidCallback onTap;

  const ChatListTile({
    super.key,
    required this.chat,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final otherUserName = chat.getOtherParticipantName(currentUserId);
    final otherUserPhoto = chat.getOtherParticipantPhoto(currentUserId);
    final unreadCount = chat.getUnreadCount(currentUserId);
    final isUnread = unreadCount > 0;

    return InkWell(
      onTap: onTap,
      splashColor: AppTheme.accent.withOpacity(0.08),
      highlightColor: AppTheme.accent.withOpacity(0.04),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.bgTertiary,
                  backgroundImage: otherUserPhoto.isNotEmpty
                      ? NetworkImage(otherUserPhoto)
                      : null,
                  child: otherUserPhoto.isEmpty
                      ? Text(
                          otherUserName[0].toUpperCase(),
                          style: AppTheme.senderName.copyWith(
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                        )
                      : null,
                ),
                // Online indicator would go here if needed
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUserName,
                    style: AppTheme.chatListName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.lastMessage,
                    style: AppTheme.chatListPreview.copyWith(
                      color: isUnread
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      fontWeight: isUnread ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormatter.formatChatListTime(chat.lastMessageTime),
                  style: AppTheme.timestamp.copyWith(
                    color: isUnread ? AppTheme.accent : AppTheme.textHint,
                  ),
                ),
                if (unreadCount > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: AppTheme.timestamp.copyWith(
                          color: AppTheme.bgPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
