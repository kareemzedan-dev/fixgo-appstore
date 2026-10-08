import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/components/custom_button.dart';
import 'package:fixgo/core/components/custom_top_error_message.dart';
import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_cubit.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_state.dart';
import 'package:fixgo/features/auth/presentation/utils/auth_message_localizer.dart';
import 'package:fixgo/features/auth/presentation/widgets/auth_header.dart';
import 'package:fixgo/features/auth/presentation/widgets/otp_fields.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/features/chat/presentation/manager/chats_cubit/chats_cubit.dart';
import 'package:fixgo/core/services/notification_services/fcm_service.dart';

class RegisterOtpView extends StatefulWidget {
  final Map<String, dynamic> data;

  const RegisterOtpView({super.key, required this.data});

  @override
  State<RegisterOtpView> createState() => _RegisterOtpViewState();
}

class _RegisterOtpViewState extends State<RegisterOtpView> {
  String enteredOtp = '';
  final GlobalKey<OtpFieldsState> otpKey = GlobalKey<OtpFieldsState>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is AuthSuccess && state.message == 'account_created') {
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

              if (widget.data['type'] == 'user') {
                context.go('/home/home');
              } else {
                context.go(
                  '/location-permission',
                  extra: {'type': widget.data['type']},
                );
              }
            });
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    AuthHeader(
                      headerTitle: l10n.login,
                      title: l10n.enterOtpTitle,
                      subtitle: l10n.enterOtpSubtitle(widget.data['phone']),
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

                        context.read<AuthCubit>().verifyRegistrationOtp(
                          expectedOtp: widget.data['verificationId'] as String,
                          phone: widget.data['phone'] as String,
                          otp: enteredOtp,
                          name: widget.data['name'] as String,
                          password: widget.data['password'] as String,
                          type: widget.data['type'] as String,
                          profession: widget.data['profession'] as String?,
                          serviceCategory:
                              widget.data['serviceCategory'] as String?,
                          yearsOfExperience:
                              widget.data['yearsOfExperience'] as int?,
                        );
                      },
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
