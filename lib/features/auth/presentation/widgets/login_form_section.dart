import 'package:flutter/material.dart';
import 'package:fixgo/core/components/custom_button.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/auth/presentation/widgets/phone_text_field.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class LoginFormSection extends StatelessWidget {
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onForgotPassword;
  final VoidCallback onLogin;
  final VoidCallback onLoginWithOtp;

  const LoginFormSection({
    super.key,
    required this.phoneController,
    required this.passwordController,
    required this.isLoading,
    required this.onForgotPassword,
    required this.onLogin,
    required this.onLoginWithOtp,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 335,
          child: Text(
            l10n.phoneNumber,
            style: TextStyle(
              fontSize: AppSizes.sp(16),
              fontWeight: FontWeight.w400,
              height: 1.60,
            ),
          ),
        ),
        const SizedBox(height: 20),
        PhoneTextField(controller: phoneController),
        const SizedBox(height: 20),
        _PasswordTextField(
          controller: passwordController,
          hintText: l10n.password,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Spacer(),
            TextButton(
              onPressed: onForgotPassword,
              child: Text(
                l10n.forgotPasswordTitle,
                style: TextStyle(
                  fontSize: AppSizes.sp(12),
                  fontWeight: FontWeight.w400,
                  height: 1.60,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const SizedBox(height: 20),
        // Container(
        //   width: double.infinity,
        //   padding: const EdgeInsets.all(12),
        //   decoration: ShapeDecoration(
        //     color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0F1),
        //     shape: RoundedRectangleBorder(
        //       borderRadius: BorderRadius.circular(16),
        //     ),
        //   ),
        //   child: Row(
        //     children: [
        //       Image.asset(
        //         AssetsManager.alert,
        //         width: AppSizes.w(16),
        //         height: AppSizes.w(16),
        //       ),
        //       const SizedBox(width: 8),
        //       Expanded(
        //         child: Text(
        //           l10n.loginInstruction,
        //           style: TextStyle(
        //             fontSize: AppSizes.sp(10),
        //             fontWeight: FontWeight.w400,
        //             height: 1.60,
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // const SizedBox(height: 28),
        CustomButton(
          text: l10n.login,
          isLoading: isLoading,
          onPressed: onLogin,
        ),
        // const SizedBox(height: 12),
        // SizedBox(
        //   width: double.infinity,
        //   height: 50,
        //   child: OutlinedButton(
        //     onPressed: isLoading ? null : onLoginWithOtp,
        //     style: OutlinedButton.styleFrom(
        //       side: BorderSide(
        //         color: ColorsManager.primaryColor.withValues(alpha: 0.5),
        //         width: 1.2,
        //       ),
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(AppSizes.r(14)),
        //       ),
        //     ),
        //     child: Row(
        //       mainAxisAlignment: MainAxisAlignment.center,
        //       children: [
        //         Icon(
        //           Icons.sms_outlined,
        //           size: AppSizes.w(18),
        //           color: ColorsManager.primaryColor,
        //         ),
        //         SizedBox(width: AppSizes.w(8)),
        //         Text(
        //           l10n.localeName == 'ar'
        //               ? 'تسجيل الدخول عبر رمز التحقق (OTP)'
        //               : 'Login with Phone OTP',
        //           style: TextStyle(
        //             color: ColorsManager.primaryColor,
        //             fontSize: AppSizes.sp(14),
        //             fontFamily: 'Alyamama',
        //             fontWeight: FontWeight.w700,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      ],
    );
  }
}

class _PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;

  const _PasswordTextField({required this.controller, required this.hintText});

  @override
  State<_PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<_PasswordTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFE4E8EF);

    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      cursorColor: ColorsManager.primaryColor,
      style: TextStyle(
        fontSize: AppSizes.sp(14),
        fontWeight: FontWeight.w600,
        height: 1.60,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          size: AppSizes.w(20),
          color: ColorsManager.primaryColor.withValues(alpha: 0.72),
        ),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscureText = !_obscureText),
          color: ColorsManager.darkGrey,
          icon: Icon(
            _obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: AppSizes.w(20),
          ),
        ),
        hintStyle: TextStyle(
          color: ColorsManager.darkGrey.withValues(alpha: 0.8),
          fontSize: AppSizes.sp(12),
          fontFamily: 'Alyamama',
          fontWeight: FontWeight.w400,
          height: 1.60,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFAFBFD),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.w(16),
          vertical: AppSizes.h(17),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(
            color: ColorsManager.primaryColor.withValues(alpha: 0.8),
            width: 1.5,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(color: borderColor.withValues(alpha: 0.7)),
        ),
      ),
    );
  }
}
