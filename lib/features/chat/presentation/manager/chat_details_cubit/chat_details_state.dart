/// presentation/manager/chat_details_cubit/chat_details_state.dart
library;

import '../../../domain/entities/message_entity.dart';

abstract class ChatDetailsState {}

class ChatDetailsInitial extends ChatDetailsState {}

class ChatDetailsLoading extends ChatDetailsState {}

class ChatDetailsLoaded extends ChatDetailsState {
  /// Newest message first.
  final List<MessageEntity> messages;

  /// Whether older messages may exist beyond the loaded page.
  final bool hasMore;

  ChatDetailsLoaded(this.messages, {this.hasMore = false});
}

/// A send/upload failed. Still carries the messages so the list stays
/// visible; the view only shows the error.
class ChatDetailsSendFailure extends ChatDetailsLoaded {
  final String message;

  ChatDetailsSendFailure(this.message, super.messages, {super.hasMore});
}

class ChatDetailsFailure extends ChatDetailsState {
  final String message;

  ChatDetailsFailure(this.message);
}
