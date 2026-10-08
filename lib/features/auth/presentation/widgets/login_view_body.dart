/// presentation/views/widgets/login_view_body.dart
/// تم استخدام CustomTopMessage بدل SnackBar بالكامل
library;

import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_cubit.dart';
import 'package:fixgo/features/auth/presentation/manager/auth_cubit/auth_state.dart';
import 'package:fixgo/features/auth/presentation/utils/auth_message_localizer.dart';
import 'package:fixgo/features/auth/presentation/widgets/login_form_section.dart';
import 'package:fixgo/l10n/app_localizations.dart';

import '../widgets/auth_header.dart';

class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final String selectedCountryCode = "+968";

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String cleanText(String text) {
    return text
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');
  }

  String normalizePhoneNumber(AppLocalizations l10n) {
    String cleaned = cleanText(phoneController.text);

    /// لازم يكون 9 أرقام
    if (cleaned.length != 8) {
      throw Exception(l10n.phoneNumberNineDigits);
    }

    /// نحول دايمًا لسعودي
    return "+968$cleaned";
  }

  void _login(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    try {
      if (phoneController.text.trim().isEmpty) {
        CustomTopMessage.show(
          context,
          message: l10n.enterPhoneNumber,
          type: MessageType.warning,
        );
        return;
      }
      if (passwordController.text.trim().isEmpty) {
        CustomTopMessage.show(
          context,
          message: l10n.enterPassword,
          type: MessageType.warning,
        );
        return;
      }
      final phone = normalizePhoneNumber(l10n);

      context.read<AuthCubit>().loginWithPassword(
        phone: phone,
        password: passwordController.text.trim(),
      );
    } catch (e) {
      CustomTopMessage.show(
        context,
        message: e.toString().replaceAll("Exception: ", ""),
        type: MessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) async {
        /// User Not Found
        if (state is AuthUserNotFound) {
          CustomTopMessage.show(
            context,
            message: AppLocalizations.of(context).phoneNotRegistered,
            type: MessageType.warning,
          );
        }

        /// Failure
        if (state is AuthFailure) {
          CustomTopMessage.show(
            context,
            message: localizeAuthMessage(
              AppLocalizations.of(context),
              state.message,
            ),
            type: MessageType.error,
          );
        }

        /// Success
        if (state is AuthSuccess) {
          CustomTopMessage.show(
            context,
            message: localizeAuthMessage(
              AppLocalizations.of(context),
              state.message,
            ),
            type: MessageType.success,
          );

          await context.read<AppSessionCubit>().loadUser();
          if (!context.mounted) return;

          Future.delayed(const Duration(milliseconds: 800), () {
            if (!context.mounted) return;
            context.go("/home/home");
          });
        }
      },
      builder: (context, state) {
        final bool isLoading = state is AuthLoading;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// Header
                  AuthHeader(
                    headerTitle: l10n.createAccount,
                    title: l10n.welcomeBack,
                    subtitle: l10n.welcomeBackSubtitle,
                    showBack: true,
                  ),

                  const SizedBox(height: 24),
                  LoginFormSection(
                    phoneController: phoneController,
                    passwordController: passwordController,
                    isLoading: isLoading,
                    onForgotPassword: () => context.push("/forgot_password"),
                    onLogin: () => _login(context),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    height: 52,
                    child: InkWell(
                      onTap: () => context.push("/role_selection"),
                      borderRadius: BorderRadius.circular(14),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: ColorsManager.secondaryColor.withValues(
                            alpha: 0.07,
                          ),
                          border: Border.all(
                            color: ColorsManager.secondaryColor.withValues(
                              alpha: 0.45,
                            ),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.createAccount,
                              style: TextStyle(
                                color: ColorsManager.secondaryColor,
                                fontFamily: 'Alyamama',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: ColorsManager.secondaryColor,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}


// TwilioFlutter twilioFlutter = TwilioFlutter(
//                           accountSid:
//                               '***REMOVED***', // replace with Account SID
//                           authToken:
//                               '***REMOVED***', // replace with Auth Token
//                           twilioNumber:
//                               '***REMOVED***', // replace with Twilio Number(With country code)
//                         );
//                         // // TwilioResponse response = await twilioFlutter.sendSMS(
//                         // //   toNumber: '+20 1200745355',
//                         // //   messageBody: 'hello world',
//                         // // );
//                         // TwilioResponse response = await twilioFlutter
//                         //     .createVerificationService(serviceName: 'OTP');
//                         // print(response.metadata?['sid']);
//                         // TwilioResponse response2 = await twilioFlutter
//                         //     .sendVerificationCode(
//                         //       verificationServiceId: response.metadata?['sid'],
//                         //       recipient: '+20 1200745355',
//                         //       verificationChannel: VerificationChannel.SMS,
//                         //     );
//                         // // print(response.toString());
//                         // print(response2.toString());
//                         TwilioResponse response = await twilioFlutter
//                             .verifyCode(
//                               verificationServiceId:
//                                   '***REMOVED***',
//                               recipient: '+20 1200745355',
//                               code: '100574',
//                             );
//                         print(response.metadata);