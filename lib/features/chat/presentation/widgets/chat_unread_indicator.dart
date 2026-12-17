import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';

/// Unread-messages badge for a chat row. Shows nothing when there are no
/// unread messages (the "delete chat" menu was removed from here).
class ChatUnreadIndicator extends StatelessWidget {
  final int unreadCount;

  const ChatUnreadIndicator({super.key, required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    if (unreadCount == 0) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p6,
        vertical: AppSizes.p4,
      ),
      decoration: const BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          unreadCount > 99 ? "99+" : unreadCount.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: AppSizes.sp(10),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
