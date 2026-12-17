import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/helper/check_subscription_exprid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/session/app_session_state.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/chat/presentation/manager/chats_cubit/chats_cubit.dart';
import 'package:fixgo/features/chat/presentation/manager/chats_cubit/chats_state.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:fixgo/features/notifications/domain/entities/notification_entity.dart';
import 'package:fixgo/features/notifications/presentation/manager/notifications_cubit.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  final bool onDarkBackground;

  const HomeHeader({super.key, this.onDarkBackground = false});

  int _getUnreadChatsCount(ChatsState state) {
    if (state is ChatsLoaded) {
      return state.allChats.fold(0, (total, chat) => total + chat.unreadCount);
    }

    return 0;
  }

  String _getSubtitle(BuildContext context, String? role) {
    if (role == "worker" || role == 'company') {
      return AppLocalizations.of(context).workerHomeSubtitle;
    }

    return AppLocalizations.of(context).customerHomeSubtitle;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSessionCubit, AppSessionState>(
      builder: (context, sessionState) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        String userName = AppLocalizations.of(context).user;
        String? role;

        if (sessionState is AppSessionAuthenticated) {
          userName = sessionState.user.name;

          role = sessionState.user.type;
        }

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p20,
            vertical: AppSizes.p12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// 👇 الحل هنا
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: AppSizes.w(3),
                      height: AppSizes.h(42),
                      decoration: BoxDecoration(
                        color: ColorsManager.secondaryColor,
                        borderRadius: BorderRadius.circular(AppSizes.r(4)),
                      ),
                    ),
                    SizedBox(width: AppSizes.w(9)),
                    Container(
                      width: AppSizes.w(38),
                      height: AppSizes.w(38),
                      decoration: BoxDecoration(
                        color: ColorsManager.secondaryColor.withValues(
                          alpha: onDarkBackground ? 0.2 : 0.09,
                        ),
                        borderRadius: BorderRadius.circular(AppSizes.r(13)),
                      ),
                      child: Center(
                        child: Image.asset(
                          AssetsManager.hi,
                          width: AppSizes.w(21),
                          height: AppSizes.w(21),
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSizes.w(10)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).homeGreeting(userName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: onDarkBackground
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontSize: AppSizes.sp(18),
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                          SizedBox(height: AppSizes.h(3)),
                          Text(
                            _getSubtitle(context, role),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.sp(12),
                              fontWeight: FontWeight.w400,
                              color: onDarkBackground
                                  ? Colors.white.withValues(alpha: 0.72)
                                  : isDark
                                  ? Colors.white70
                                  : ColorsManager.darkGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// Right Section
              BlocBuilder<ChatsCubit, ChatsState>(
                builder: (context, chatState) {
                  final unreadCount = _getUnreadChatsCount(chatState);

                  return Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (checksubscriptionExpired(
                                context
                                    .read<AppSessionCubit>()
                                    .currentSubscription
                                    ?.endDate,
                              ) ??
                              false) {
                            CustomTopMessage.show(
                              context,
                              message: AppLocalizations.of(
                                context,
                              ).subscription_expired,
                              type: MessageType.warning,
                            );
                            return;
                          }
                          if (kIsWeb) {
                            context.go('/chats');
                          } else {
                            context.push('/chats');
                          }
                        },
                        child: NotificationIcon(
                          icon: AssetsManager.chatBubbleOutline,
                          count: unreadCount,
                          onDarkBackground: onDarkBackground,
                        ),
                      ),

                      SizedBox(width: AppSizes.w(12)),

                      BlocBuilder<AppSessionCubit, AppSessionState>(
                        builder: (context, sessionState) {
                          if (sessionState is AppSessionAuthenticated) {
                            final userId = sessionState.user.uid;

                            /// 🔥 تشغيل الاستماع (مرة واحدة)
                            context.read<NotificationsCubit>().listen(userId);

                            return BlocBuilder<
                              NotificationsCubit,
                              List<NotificationEntity>
                            >(
                              builder: (context, state) {
                                final unreadCount = context
                                    .read<NotificationsCubit>()
                                    .unreadCount;

                                return InkWell(
                                  onTap: () {
                                    context.push("/notifications");
                                  },
                                  child: NotificationIcon(
                                    icon: AssetsManager.settings4,
                                    count: unreadCount,
                                    onDarkBackground: onDarkBackground,
                                  ),
                                );
                              },
                            );
                          }

                          return const SizedBox();
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class NotificationIcon extends StatelessWidget {
  final String icon;
  final int count;
  final bool onDarkBackground;

  const NotificationIcon({
    super.key,
    required this.icon,
    required this.count,
    this.onDarkBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = onDarkBackground
        ? Colors.white.withValues(alpha: 0.18)
        : isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFE8E8E8);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: AppSizes.w(42),
          height: AppSizes.h(42),
          decoration: BoxDecoration(
            color: onDarkBackground
                ? Colors.white.withValues(alpha: 0.12)
                : isDark
                ? const Color(0Xff1E1E1E)
                : Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.r(14)),
            border: Border.all(color: borderColor),
          ),
          child: Center(
            child: Image.asset(
              color: onDarkBackground
                  ? Colors.white
                  : isDark
                  ? const Color(0xFFF0F0F1)
                  : ColorsManager.primaryColor,
              icon,
              height: AppSizes.w(20),
              width: AppSizes.w(20),
            ),
          ),
        ),

        if (count > 0)
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              constraints: BoxConstraints(
                minWidth: AppSizes.w(17),
                minHeight: AppSizes.h(17),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.w(4),
                vertical: AppSizes.h(2),
              ),
              decoration: const BoxDecoration(
                color: ColorsManager.secondaryColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                count > 99 ? "99+" : count.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.sp(10),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
