import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../../../contacts/data/models/user_model.dart';

final chatRepositoryProvider = Provider((ref) => ChatRepository(
      firestore: FirebaseFirestore.instance,
    ));

class ChatRepository {
  final FirebaseFirestore firestore;

  ChatRepository({required this.firestore});

  Stream<List<ChatModel>> getChats(String uid) {
    try {
      return firestore
          .collection(FirebaseConstants.chatsCollection)
          .where('participants', arrayContains: uid)
          .snapshots()
          .map((snapshot) {
        final chats = snapshot.docs
            .map((doc) => ChatModel.fromMap(doc.data()))
            .toList();
        // Sort in Dart — avoids requiring a composite Firestore index
        chats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
        return chats;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    try {
      return firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .collection(FirebaseConstants.messagesSubCollection)
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<String> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    required String type,
  }) async {
    try {
      final messageId = firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .collection(FirebaseConstants.messagesSubCollection)
          .doc()
          .id;

      final message = MessageModel(
        messageId: messageId,
        senderId: senderId,
        type: type,
        content: content,
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Add message to subcollection
      await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .collection(FirebaseConstants.messagesSubCollection)
          .doc(messageId)
          .set(message.toMap());

      // Update chat document
      final chatDoc = await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (chatDoc.exists) {
        final chat = ChatModel.fromMap(chatDoc.data()!);
        final otherUserId = chat.getOtherParticipantId(senderId);
        final currentUnreadCount = chat.unreadCount[otherUserId] ?? 0;

        String lastMsgPreview = content;
        if (type == FirebaseConstants.messageTypeImage) {
          lastMsgPreview = '📷 Photo';
        } else if (type == FirebaseConstants.messageTypeFile) {
          try {
            final fileData = json.decode(content);
            final fileName = fileData['name'] ?? 'File';
            lastMsgPreview = '📁 $fileName';
          } catch (_) {
            lastMsgPreview = '📁 File';
          }
        }

        await firestore
            .collection(FirebaseConstants.chatsCollection)
            .doc(chatId)
            .update({
          'lastMessage': lastMsgPreview,
          'lastMessageTime': Timestamp.now(),
          'lastMessageSenderId': senderId,
          'unreadCount.$otherUserId': currentUnreadCount + 1,
        });
      }

      return messageId;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markMessagesAsRead(String chatId, String currentUserId) async {
    try {
      final chatDoc = await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (!chatDoc.exists) return;

      final chat = ChatModel.fromMap(chatDoc.data()!);
      final otherUserId = chat.getOtherParticipantId(currentUserId);

      // Reset unread count for current user first
      await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .update({
        'unreadCount.$currentUserId': 0,
      });

      // Get unread messages sent by the other user
      final messagesSnapshot = await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .collection(FirebaseConstants.messagesSubCollection)
          .where('senderId', isEqualTo: otherUserId)
          .where('isRead', isEqualTo: false)
          .get();

      if (messagesSnapshot.docs.isNotEmpty) {
        // Mark each as read
        final batch = firestore.batch();
        for (var doc in messagesSnapshot.docs) {
          batch.update(doc.reference, {
            'isRead': true,
            'readAt': Timestamp.now(),
          });
        }
        await batch.commit();
      }
    } catch (e) {
      debugPrint('Error in markMessagesAsRead: $e');
    }
  }

  Future<String> createOrGetChat(
    String uid1,
    String uid2,
    UserModel otherUser,
    UserModel currentUser,
  ) async {
    try {
      // Check if chat already exists
      final existingChats = await firestore
          .collection(FirebaseConstants.chatsCollection)
          .where('participants', arrayContains: uid1)
          .get();

      for (var doc in existingChats.docs) {
        final chat = ChatModel.fromMap(doc.data());
        if (chat.participants.contains(uid2)) {
          return chat.chatId;
        }
      }

      // Create new chat
      final chatId = firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc()
          .id;

      final chat = ChatModel(
        chatId: chatId,
        participants: [uid1, uid2],
        participantNames: {
          uid1: currentUser.displayName,
          uid2: otherUser.displayName,
        },
        participantPhotos: {
          uid1: currentUser.photoUrl,
          uid2: otherUser.photoUrl,
        },
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        lastMessageSenderId: '',
        unreadCount: {uid1: 0, uid2: 0},
        createdAt: DateTime.now(),
      );

      await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .set(chat.toMap());

      return chatId;
    } catch (e) {
      rethrow;
    }
  }

  Future<ChatModel?> getChatById(String chatId) async {
    try {
      final doc = await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (doc.exists) {
        return ChatModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateTypingStatus(
    String chatId,
    String uid,
    bool isTyping,
  ) async {
    try {
      await firestore
          .collection(FirebaseConstants.chatsCollection)
          .doc(chatId)
          .update({
        'typing.$uid': isTyping,
        'typingTimestamp.$uid': Timestamp.now(),
      });
    } catch (e) {
      // Silently fail
    }
  }
}
