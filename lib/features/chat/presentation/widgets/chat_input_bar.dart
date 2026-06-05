import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ChatInputBar extends StatefulWidget {
  final Function(String) onSendText;
  final VoidCallback onAttachmentTap;

  const ChatInputBar({
    super.key,
    required this.onSendText,
    required this.onAttachmentTap,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _hasText = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSendText(text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            onPressed: widget.onAttachmentTap,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              style: AppTheme.messageText,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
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
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Container(
              key: ValueKey(_hasText),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _hasText ? AppTheme.accent : AppTheme.bgTertiary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(_hasText ? Icons.send : Icons.mic),
                color: _hasText ? AppTheme.bgPrimary : AppTheme.textSecondary,
                onPressed: _hasText ? _send : () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
