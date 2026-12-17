/// presentation/manager/chat_details_cubit/chat_details_cubit.dart

library;

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/message_entity.dart';
import '../../../domain/use_cases/get_messages_use_case.dart';
import '../../../domain/use_cases/send_document_use_case.dart';
import '../../../domain/use_cases/send_image_use_case.dart';
import '../../../domain/use_cases/send_message_use_case.dart';
import '../../../domain/use_cases/mark_as_read_use_case.dart';
import 'chat_details_state.dart';

@injectable
class ChatDetailsCubit extends Cubit<ChatDetailsState> {
  final GetMessagesUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final SendImageUseCase sendImageUseCase;
  final SendDocumentUseCase sendDocumentUseCase;
  final MarkAsReadUseCase markAsReadUseCase;

  static const _pageSize = 50;

  StreamSubscription<List<MessageEntity>>? _messagesSub;
  String? _chatId;
  String? _myId;
  int _limit = _pageSize;
  List<MessageEntity> _messages = const [];
  bool _hasMore = false;
  bool _loadingOlder = false;

  /// Id of the newest incoming message we already marked as read.
  String? _lastMarkedId;

  ChatDetailsCubit(
    this.getMessagesUseCase,
    this.sendMessageUseCase,
    this.sendImageUseCase,
    this.sendDocumentUseCase,
    this.markAsReadUseCase,
  ) : super(ChatDetailsInitial());

  void getMessages(String chatId, {required String myId}) {
    _chatId = chatId;
    _myId = myId;
    _limit = _pageSize;
    _messages = const [];
    _hasMore = false;
    _lastMarkedId = null;
    emit(ChatDetailsLoading());
    _subscribe();
  }

  /// Loads the next page of older messages (called when the user scrolls
  /// to the top of the conversation).
  void loadOlder() {
    if (_chatId == null || !_hasMore || _loadingOlder) return;
    _loadingOlder = true;
    _limit += _pageSize;
    _subscribe();
  }

  /// Stops listening when the chat screen closes, so we don't keep paying
  /// for live updates of a conversation nobody is looking at.
  void stopListening() {
    _messagesSub?.cancel();
    _messagesSub = null;
    _chatId = null;
    _messages = const [];
    if (!isClosed) emit(ChatDetailsInitial());
  }

  void _subscribe() {
    final chatId = _chatId!;
    _messagesSub?.cancel();
    _messagesSub = getMessagesUseCase(chatId: chatId, limit: _limit).listen(
      (messages) {
        _loadingOlder = false;
        _messages = messages;
        _hasMore = messages.length >= _limit;
        emit(ChatDetailsLoaded(messages, hasMore: _hasMore));
        _markIncomingAsRead(chatId, messages);
      },
      onError: (e) {
        _loadingOlder = false;
        emit(ChatDetailsFailure(e.toString()));
      },
    );
  }

  void _markIncomingAsRead(String chatId, List<MessageEntity> messages) {
    final myId = _myId;
    if (myId == null) return;

    // messages are newest first.
    final newestIncoming = messages
        .where((m) => m.senderId != myId)
        .firstOrNull;
    if (newestIncoming == null || newestIncoming.id == _lastMarkedId) return;

    _lastMarkedId = newestIncoming.id;
    markAsRead(chatId: chatId);
  }

  Future<void> sendMessage({
    required String otherUserId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;
    await _guard(
      () => sendMessageUseCase(otherUserId: otherUserId, text: text.trim()),
    );
  }

  Future<void> sendImage({required String otherUserId}) {
    return _guard(() => sendImageUseCase(otherUserId: otherUserId));
  }

  Future<void> sendDocument({required String otherUserId}) {
    return _guard(() => sendDocumentUseCase(otherUserId: otherUserId));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (isClosed) return;
      emit(ChatDetailsSendFailure(e.toString(), _messages, hasMore: _hasMore));
    }
  }

  Future<void> markAsRead({required String chatId}) async {
    try {
      await markAsReadUseCase(chatId: chatId);
    } catch (_) {
      // Not critical; it will be retried on the next incoming message.
      _lastMarkedId = null;
    }
  }

  @override
  Future<void> close() {
    _messagesSub?.cancel();
    return super.close();
  }
}
