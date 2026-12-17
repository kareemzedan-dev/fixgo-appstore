import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:fixgo/features/chat/presentation/manager/chat_details_cubit/chat_details_cubit.dart';
import 'package:fixgo/features/chat/presentation/manager/chat_details_cubit/chat_details_state.dart';
import 'package:fixgo/features/chat/presentation/widgets/custom_chat_header.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_messages_list.dart';
import 'package:fixgo/features/chat/presentation/widgets/chat_message_input_section.dart';

class ChatDetailsView extends StatefulWidget {
  /// بدل chatId أصبح otherUserId
  final String otherUserId;

  const ChatDetailsView({super.key, required this.otherUserId});

  @override
  State<ChatDetailsView> createState() => ChatDetailsViewState();
}

class ChatDetailsViewState extends State<ChatDetailsView> {
  final TextEditingController messageController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  late final ChatDetailsCubit _cubit;
  late final String currentUserId;
  late final String chatId;

  @override
  void initState() {
    super.initState();

    _cubit = context.read<ChatDetailsCubit>();

    /// توليد chatId داخليًا
    currentUserId = context.read<AppSessionCubit>().currentUser!.uid;

    final ids = [currentUserId, widget.otherUserId]..sort();

    chatId = "${ids[0]}_${ids[1]}";

    // Also marks the chat as read as incoming messages arrive.
    _cubit.getMessages(chatId, myId: currentUserId);

    scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _cubit.stopListening();

    messageController.dispose();

    scrollController.removeListener(_handleScroll);

    scrollController.dispose();

    super.dispose();
  }

  /// The list is reversed, so the end of the scroll extent is the oldest
  /// message: load the next page when the user gets close to it.
  void _handleScroll() {
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _cubit.loadOlder();
    }
  }

  void _scrollToLatest() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    // Clear right away so a double tap can't send twice and typing isn't
    // lost while the message is being sent.
    messageController.clear();
    _scrollToLatest();

    await _cubit.sendMessage(otherUserId: widget.otherUserId, text: text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: AppSizes.h(16)),

            CustomChatHeader(
              title: AppLocalizations.of(context).chatTitle,
              showEditButton: false,
            ),

            SizedBox(height: AppSizes.h(16)),

            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSizes.p20),
                child: BlocConsumer<ChatDetailsCubit, ChatDetailsState>(
                  listenWhen: (_, state) =>
                      state is ChatDetailsSendFailure ||
                      state is ChatDetailsFailure,
                  listener: (context, state) {
                    final message = state is ChatDetailsSendFailure
                        ? state.message
                        : (state as ChatDetailsFailure).message;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(message)));
                  },
                  buildWhen: (_, state) => state is! ChatDetailsSendFailure,
                  builder: (context, state) {
                    if (state is ChatDetailsLoading ||
                        state is ChatDetailsInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is ChatDetailsLoaded) {
                      if (state.messages.isEmpty) {
                        return Center(
                          child: Text(AppLocalizations.of(context).noMessages),
                        );
                      }

                      return ChatMessagesList(
                        scrollController: scrollController,
                        messages: state.messages,
                        currentUserId: currentUserId,
                        hasMore: state.hasMore,
                      );
                    }

                    return const SizedBox();
                  },
                ),
              ),
            ),

            ChatMessageInputSection(
              controller: messageController,

              onSend: sendMessage,

              onImage: () {
                _cubit.sendImage(otherUserId: widget.otherUserId);
              },

              onDocument: () {
                _cubit.sendDocument(otherUserId: widget.otherUserId);
              },
            ),
          ],
        ),
      ),
    );
  }
}
