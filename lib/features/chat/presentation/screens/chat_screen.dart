import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../providers/chat_provider.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../media/presentation/widgets/image_message_widget.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _uploadStatus = '';

  Future<void> _pickAndUploadImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
      );

      if (pickedFile == null) return;

      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
        _uploadStatus = 'Uploading image...';
      });

      // Use XFile directly, no conversion needed
      await ref.read(chatControllerProvider).uploadAndSendImage(
        chatId: widget.chatId,
        file: pickedFile,
        onProgress: (progress) {
          setState(() {
            _uploadProgress = progress;
          });
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _pickAndUploadFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true, // Force reading bytes (needed for web)
      );

      if (result == null) return;

      final pickedFile = result.files.single;
      final fileName = pickedFile.name;
      
      // Convert PlatformFile to XFile
      XFile xFile;
      if (pickedFile.bytes != null) {
        // Web or when bytes are available: use fromData
        xFile = XFile.fromData(
          pickedFile.bytes!,
          name: fileName,
        );
      } else if (pickedFile.path != null) {
        // Mobile when bytes not available: use path
        xFile = XFile(pickedFile.path!);
      } else {
        throw Exception('No file data available');
      }
      
      // Format file size
      final bytes = pickedFile.size;
      String fileSizeStr = '${(bytes / 1024).toStringAsFixed(1)} KB';
      if (bytes > 1024 * 1024) {
        fileSizeStr = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }

      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
        _uploadStatus = 'Uploading $fileName...';
      });

      await ref.read(chatControllerProvider).uploadAndSendFile(
        chatId: widget.chatId,
        file: xFile,
        fileName: fileName,
        fileSize: fileSizeStr,
        onProgress: (progress) {
          setState(() {
            _uploadProgress = progress;
          });
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Send Attachment',
                  style: AppTheme.chatListName.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAttachmentOption(
                      icon: Icons.image_outlined,
                      label: 'Image',
                      color: Colors.blue,
                      onTap: () {
                        Navigator.pop(context);
                        _pickAndUploadImage();
                      },
                    ),
                    _buildAttachmentOption(
                      icon: Icons.insert_drive_file_outlined,
                      label: 'Document',
                      color: Colors.green,
                      onTap: () {
                        Navigator.pop(context);
                        _pickAndUploadFile();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.timestamp.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Mark messages as read as soon as the chat screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatControllerProvider).markAsRead(widget.chatId);
    });
  }

  @override
  void dispose() {
    // Mark as read again when leaving the chat to clear the badge
    ref.read(chatControllerProvider).markAsRead(widget.chatId);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    try {
      await ref.read(chatControllerProvider).sendTextMessage(
            chatId: widget.chatId,
            content: message,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(timestamp);
    } else if (difference.inDays == 1) {
      return 'Yesterday ${DateFormat('HH:mm').format(timestamp)}';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE HH:mm').format(timestamp);
    } else {
      return DateFormat('MMM d, HH:mm').format(timestamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesStreamProvider(widget.chatId));
    final chatAsync = ref.watch(chatByIdProvider(widget.chatId));

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.bgPrimary,
            border: Border(
              bottom: BorderSide(
                color: AppTheme.accent,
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
                    onPressed: () async {
                      await ref.read(chatControllerProvider).markAsRead(widget.chatId);
        if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/chats');
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: chatAsync.when(
                      data: (chat) {
                        if (chat == null) {
                          return Text(
                            'Chat',
                            style: AppTheme.chatListName.copyWith(
                              fontSize: 18,
                            ),
                          );
                        }
                        final currentUserId = ref.read(authRepositoryProvider).currentUser?.uid ?? '';
                        final otherUserName = chat.getOtherParticipantName(currentUserId);
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              otherUserName,
                              style: AppTheme.chatListName.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              'online', // Replace with actual status
                              style: AppTheme.timestamp.copyWith(
                                color: AppTheme.textHint,
                              ),
                            ),
                          ],
                        );
                      },
                      loading: () => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Loading...',
                            style: AppTheme.chatListName.copyWith(
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      error: (error, _) => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Error',
                            style: AppTheme.chatListName.copyWith(
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    color: AppTheme.textPrimary,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: messagesAsync.when(
                  data: (messages) {
                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'No messages yet\nSay hello! 👋',
                          textAlign: TextAlign.center,
                          style: AppTheme.chatListPreview.copyWith(
                            color: AppTheme.textHint,
                          ),
                        ),
                      );
                    }
                    
                    // Scroll to bottom when new messages arrive
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                      }
                    });
                    
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == ref.read(authRepositoryProvider).currentUser?.uid;
                        final isImage = message.type == FirebaseConstants.messageTypeImage;
                        
                        Widget messageContentWidget;
                        
                        if (message.type == FirebaseConstants.messageTypeImage) {
                          messageContentWidget = ImageMessageWidget(
                            imageUrl: message.content,
                            onTap: () {
                              context.push('/image-viewer', extra: {'imageUrl': message.content});
                            },
                          );
                        } else if (message.type == FirebaseConstants.messageTypeFile) {
                          String fileName = 'File Attachment';
                          String fileSize = '';
                          String fileUrl = '';
                          
                          try {
                            final fileData = json.decode(message.content);
                            fileUrl = fileData['url'] ?? '';
                            fileName = fileData['name'] ?? 'File Attachment';
                            fileSize = fileData['size'] ?? '';
                          } catch (_) {
                            fileUrl = message.content;
                          }
                          
                          messageContentWidget = InkWell(
                            onTap: () async {
                              if (fileUrl.isNotEmpty) {
                                final uri = Uri.parse(fileUrl);
                                if (await canLaunchUrl(uri)) {
                                  // Try to launch, let browser handle it
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.bgTertiary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.borderSubtle,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppTheme.accent.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.insert_drive_file_outlined,
                                      color: AppTheme.accent,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fileName,
                                          style: AppTheme.messageText.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (fileSize.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            fileSize,
                                            style: AppTheme.timestamp.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.open_in_new,
                                    color: AppTheme.textSecondary,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          messageContentWidget = Text(
                            message.content,
                            style: AppTheme.messageText,
                          );
                        }
                        
                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: isImage 
                                ? EdgeInsets.zero 
                                : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: isImage 
                                  ? Colors.transparent 
                                  : (isMe ? AppTheme.bubbleSent : AppTheme.bubbleRecv),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                messageContentWidget,
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                    _formatTime(message.timestamp),
                                    style: AppTheme.timestamp.copyWith(
                                      fontSize: 10,
                                      color: isImage ? Colors.white70 : AppTheme.textHint,
                                    ),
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
                      'Error loading messages\n${error.toString()}',
                      textAlign: TextAlign.center,
                      style: AppTheme.chatListPreview.copyWith(
                        color: AppTheme.textHint,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgPrimary,
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.borderStrong,
                      width: 1,
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.attach_file),
                      color: AppTheme.textSecondary,
                      onPressed: _showAttachmentSheet,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: AppTheme.messageText,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'Type a message',
                          hintStyle: TextStyle(color: AppTheme.textHint),
                          filled: true,
                          fillColor: AppTheme.bgTertiary,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.accent,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send),
                        color: AppTheme.bgPrimary,
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isUploading)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: AppTheme.bgSecondary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _uploadStatus,
                            style: AppTheme.chatListPreview.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_uploadProgress > 0) ...[
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: _uploadProgress,
                                backgroundColor: AppTheme.bgTertiary,
                                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
