import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../../media/data/repositories/cloudinary_repository.dart';
import '../../../../core/constants/firebase_constants.dart';

final chatsStreamProvider = StreamProvider.family<List<ChatModel>, String>(
  (ref, uid) {
    final chatRepository = ref.watch(chatRepositoryProvider);
    return chatRepository.getChats(uid);
  },
);

final messagesStreamProvider = StreamProvider.family<List<MessageModel>, String>(
  (ref, chatId) {
    final chatRepository = ref.watch(chatRepositoryProvider);
    return chatRepository.getMessages(chatId);
  },
);

final chatByIdProvider = FutureProvider.family<ChatModel?, String>(
  (ref, chatId) async {
    final chatRepository = ref.watch(chatRepositoryProvider);
    return await chatRepository.getChatById(chatId);
  },
);

final chatControllerProvider = Provider((ref) {
  return ChatController(
    chatRepository: ref.watch(chatRepositoryProvider),
    cloudinaryRepository: ref.watch(cloudinaryRepositoryProvider),
  );
});

class ChatController {
  final ChatRepository chatRepository;
  final CloudinaryRepository cloudinaryRepository;

  ChatController({
    required this.chatRepository,
    required this.cloudinaryRepository,
  });

  Future<void> sendTextMessage({
    required String chatId,
    required String content,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    await chatRepository.sendMessage(
      chatId: chatId,
      senderId: currentUser.uid,
      content: content,
      type: FirebaseConstants.messageTypeText,
    );
  }

  Future<void> sendImageMessage({
    required String chatId,
    required String imageUrl,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    await chatRepository.sendMessage(
      chatId: chatId,
      senderId: currentUser.uid,
      content: imageUrl,
      type: FirebaseConstants.messageTypeImage,
    );
  }

  Future<void> sendFileMessage({
    required String chatId,
    required String fileJson,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    await chatRepository.sendMessage(
      chatId: chatId,
      senderId: currentUser.uid,
      content: fileJson,
      type: FirebaseConstants.messageTypeFile,
    );
  }

  Future<void> uploadAndSendImage({
    required String chatId,
    required XFile file,
    required Function(double progress) onProgress,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    final imageUrl = await cloudinaryRepository.uploadChatImage(
      file,
      currentUser.uid,
      onProgress,
    );

    await sendImageMessage(chatId: chatId, imageUrl: imageUrl);
  }

  Future<void> uploadAndSendFile({
    required String chatId,
    required XFile file,
    required String fileName,
    required String fileSize,
    required Function(double progress) onProgress,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    final fileUrl = await cloudinaryRepository.uploadChatFile(
      file,
      currentUser.uid,
      onProgress,
    );

    final fileData = {
      'url': fileUrl,
      'name': fileName,
      'size': fileSize,
    };
    final fileJson = json.encode(fileData);

    await sendFileMessage(chatId: chatId, fileJson: fileJson);
  }

  Future<void> markAsRead(String chatId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    await chatRepository.markMessagesAsRead(chatId, currentUser.uid);
  }
}
