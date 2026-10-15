/// presentation/views/widgets/login_view_body.dart
/// تم استخدام CustomTopMessage بدل SnackBar بالكامل
library;

import 'package:fixgo/core/helper/phone_number_helper.dart';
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

  String normalizePhoneNumber(AppLocalizations l10n) {
    try {
      return PhoneNumberHelper.normalize(phoneController.text);
    } catch (_) {
      throw Exception(l10n.phoneNumberNineDigits);
    }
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

  void _loginWithOtp(BuildContext context) {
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
      final phone = normalizePhoneNumber(l10n);

      context.read<AuthCubit>().sendLoginOtp(phone);
    } catch (e) {
      CustomTopMessage.show(
        context,
        message: e.toString().replaceAll("Exception: ", ""),
        type: MessageType.error,
      );
    }
  }

  void _showUserNotFoundDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.phoneNotRegistered,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          l10n.localeName == 'ar'
              ? 'هذا الرقم غير مسجل في النظام. هل ترغب في إنشاء حساب جديد الآن؟'
              : 'This phone number is not registered. Would you like to create a new account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              l10n.localeName == 'ar' ? 'إلغاء' : 'Cancel',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsManager.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.push("/role_selection");
            },
            child: Text(
              l10n.createAccount,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) async {
        /// User Not Found: Offer to route to registration
        if (state is AuthUserNotFound) {
          CustomTopMessage.show(
            context,
            message: AppLocalizations.of(context).phoneNotRegistered,
            type: MessageType.warning,
          );
          _showUserNotFoundDialog(context, l10n);
        }

        /// Rate limited
        if (state is AuthRateLimited) {
          CustomTopMessage.show(
            context,
            message: l10n.localeName == 'ar'
                ? 'يرجى الانتظار ${state.waitTimeSeconds} ثانية قبل إعادة المحاولة'
                : 'Please wait ${state.waitTimeSeconds} seconds before trying again.',
            type: MessageType.warning,
          );
        }

        /// OTP Sent for login: Navigate to OTP view
        if (state is OtpSent) {
          context.push(
            "/login_otp",
            extra: {
              'phone': normalizePhoneNumber(l10n),
              'waitTimeSeconds': state.waitTimeSeconds,
            },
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
                    onLoginWithOtp: () => _loginWithOtp(context),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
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


