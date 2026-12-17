/// presentation/manager/chats_cubit/chats_state.dart
library;

import '../../../domain/entities/chat_entity.dart';

abstract class ChatsState {}

class ChatsInitial extends ChatsState {}

class ChatsLoading extends ChatsState {}

class ChatsLoaded extends ChatsState {
  /// Chats shown in the list (filtered by the current search).
  final List<ChatEntity> chats;

  /// Every chat, regardless of search — use for totals like unread badges.
  final List<ChatEntity> allChats;

  ChatsLoaded(this.chats, {List<ChatEntity>? allChats})
    : allChats = allChats ?? chats;
}

class ChatsFailure extends ChatsState {
  final String message;

  ChatsFailure(this.message);
}
