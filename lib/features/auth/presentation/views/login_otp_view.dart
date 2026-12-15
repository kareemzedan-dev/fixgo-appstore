import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/components/custom_button.dart';
import 'package:fixgo/core/components/custom_top_error_message.dart';
import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_cubit.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_state.dart';
import 'package:fixgo/features/auth/presentation/utils/auth_message_localizer.dart';
import 'package:fixgo/features/auth/presentation/widgets/auth_header.dart';
import 'package:fixgo/features/auth/presentation/widgets/otp_fields.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/features/chat/presentation/manager/chats_cubit/chats_cubit.dart';
import 'package:fixgo/core/services/notification_services/fcm_service.dart';

class LoginOtpView extends StatefulWidget {
  final Map<String, dynamic> data;

  const LoginOtpView({super.key, required this.data});

  @override
  State<LoginOtpView> createState() => _LoginOtpViewState();
}

class _LoginOtpViewState extends State<LoginOtpView> {
  String enteredOtp = '';
  final GlobalKey<OtpFieldsState> otpKey = GlobalKey<OtpFieldsState>();
  late int seconds;
  bool canResend = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    final initialWait = widget.data['waitTimeSeconds'];
    final wait = (initialWait is int && initialWait > 0) ? initialWait : 60;
    startTimer(wait);
  }

  void startTimer(int waitDuration) {
    timer?.cancel();
    setState(() {
      canResend = false;
      seconds = waitDuration;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds <= 1) {
        if (mounted) {
          setState(() {
            canResend = true;
            seconds = 0;
          });
        }
        t.cancel();
      } else {
        if (mounted) {
          setState(() => seconds--);
        }
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String _formatTimer() {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = widget.data['phone'] as String? ?? '';

    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is AuthSuccess &&
              (state.message == 'login_success' ||
                  state.message == 'register_success')) {
            CustomTopMessage.show(
              context,
              message: localizeAuthMessage(l10n, state.message),
              type: MessageType.success,
            );

            FcmService.syncToken();
            await context.read<AppSessionCubit>().loadUser();
            if (!context.mounted) return;
            context.read<ChatsCubit>().getChats();

            Future.delayed(const Duration(milliseconds: 800), () {
              if (!context.mounted) return;
              context.go('/home/home');
            });
          } else if (state is OtpSent) {
            startTimer(state.waitTimeSeconds);
            CustomTopMessage.show(
              context,
              message: l10n.otpResent,
              type: MessageType.success,
            );
          } else if (state is AuthRateLimited) {
            startTimer(state.waitTimeSeconds);
            CustomTopErrorMessage.show(
              context,
              message: l10n.localeName == 'ar'
                  ? 'يرجى الانتظار ${state.waitTimeSeconds} ثانية قبل المحاولة مرة أخرى'
                  : 'Please wait ${state.waitTimeSeconds} seconds before trying again.',
            );
          } else if (state is AuthInvalidCode) {
            otpKey.currentState?.clearOtp();
            CustomTopErrorMessage.show(
              context,
              message: localizeAuthMessage(l10n, state.message),
            );
          } else if (state is AuthCodeExpired) {
            otpKey.currentState?.clearOtp();
            CustomTopErrorMessage.show(
              context,
              message: localizeAuthMessage(l10n, state.message),
            );
          } else if (state is AuthUserNotFound) {
            CustomTopErrorMessage.show(
              context,
              message: l10n.phoneNotRegistered,
            );
          } else if (state is AuthFailure) {
            otpKey.currentState?.clearOtp();
            CustomTopErrorMessage.show(
              context,
              message: localizeAuthMessage(l10n, state.message),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    AuthHeader(
                      headerTitle: l10n.createAccount,
                      title: l10n.enterOtpTitle,
                      subtitle: l10n.enterOtpSubtitle(phone),
                      showBack: true,
                    ),
                    const SizedBox(height: 40),
                    OtpFields(
                      key: otpKey,
                      length: 6,
                      onCompleted: (otp) => enteredOtp = otp,
                    ),
                    const SizedBox(height: 40),
                    CustomButton(
                      text: l10n.confirm,
                      isLoading: state is AuthLoading,
                      onPressed: () {
                        if (enteredOtp.length != 6) {
                          CustomTopErrorMessage.show(
                            context,
                            message: l10n.enterFullOtp,
                          );
                          return;
                        }

                        context.read<AuthCubit>().verifySignInOtp(
                          verificationId: phone,
                          otp: enteredOtp,
                          phone: phone,
                        );
                      },
                    ),
                    SizedBox(height: AppSizes.h(20)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: canResend && state is! AuthLoading
                              ? () => context.read<AuthCubit>().sendLoginOtp(
                                  phone,
                                )
                              : null,
                          child: Text(
                            l10n.resendOtp,
                            style: TextStyle(
                              fontSize: AppSizes.sp(15),
                              fontWeight: FontWeight.w600,
                              color: canResend ? Colors.blue : Colors.grey,
                            ),
                          ),
                        ),
                        if (!canResend) ...[
                          SizedBox(width: AppSizes.w(12)),
                          Text(
                            _formatTimer(),
                            style: TextStyle(
                              fontSize: AppSizes.sp(14),
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
