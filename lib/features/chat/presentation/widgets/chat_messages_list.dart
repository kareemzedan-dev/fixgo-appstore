import 'package:flutter/material.dart';
import 'package:fixgo/features/chat/domain/entities/message_entity.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_date_badge.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_sender_message.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_receiver_message.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_image_message.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_document_message.dart';
import 'package:fixgo/core/utils/app_sizes.dart';

/// Reversed list: index 0 is the newest message at the bottom, so new
/// messages appear without manual scrolling and loading older pages doesn't
/// make the list jump.
class ChatMessagesList extends StatelessWidget {
  final ScrollController scrollController;

  /// Newest first.
  final List<MessageEntity> messages;
  final String currentUserId;
  final bool hasMore;

  const ChatMessagesList({
    super.key,
    required this.scrollController,
    required this.messages,
    required this.currentUserId,
    this.hasMore = false,
  });

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: messages.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final message = messages[index];
        final older = index + 1 < messages.length ? messages[index + 1] : null;
        // Show a date separator above the first message of each day.
        final showDate =
            older == null || !_sameDay(older.createdAt, message.createdAt);

        return Padding(
          key: ValueKey(message.id),
          padding: EdgeInsets.only(top: AppSizes.h(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDate) ...[
                Center(child: ChatDateBadge(date: message.createdAt)),
                SizedBox(height: AppSizes.h(16)),
              ],
              _buildMessage(message),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessage(MessageEntity message) {
    final isMe = message.senderId == currentUserId;

    if (message.type == "image") {
      return ChatImageMessage(image: message.text, isMe: isMe);
    }
    if (message.type == "document") {
      return ChatDocumentMessage(
        fileUrl: message.fileUrl,
        fileName: message.fileName,
        fileSize: message.fileSize,
        extension: message.fileExtension,
        isMe: isMe,
      );
    }
    if (isMe) {
      return ChatSenderMessage(
        text: message.text,
        createdAt: message.createdAt,
      );
    }
    return ChatReceiverMessage(
      text: message.text,
      createdAt: message.createdAt,
    );
  }
}
