import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class PhoneTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const PhoneTextField({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFE4E8EF);
    final focusedBorderColor = ColorsManager.primaryColor.withValues(
      alpha: 0.8,
    );
    final errorColor = Theme.of(context).colorScheme.error;
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.r(16)),
      borderSide: BorderSide(color: borderColor),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.r(16)),
      borderSide: BorderSide(color: focusedBorderColor, width: 1.5),
    );

    return TextFormField(
      enabled: enabled,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(8),
      ],
      textAlign: TextAlign.right,
      textAlignVertical: TextAlignVertical.center,
      cursorColor: focusedBorderColor,
      style: TextStyle(
        fontSize: AppSizes.sp(14),
        fontWeight: FontWeight.w600,
        height: 1.60,
      ),
      decoration: InputDecoration(
        hintText: l10n.phoneNumber,
        prefixIconConstraints: BoxConstraints(
          minWidth: AppSizes.w(112),
          maxWidth: AppSizes.w(120),
          minHeight: AppSizes.h(56),
        ),
        prefixIcon: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.w(10),
            end: AppSizes.w(8),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.w(8)),
            decoration: BoxDecoration(
              color: ColorsManager.primaryColor.withValues(
                alpha: isDark ? 0.22 : 0.06,
              ),
              borderRadius: BorderRadius.circular(AppSizes.r(11)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.phone_iphone_rounded,
                  size: AppSizes.w(17),
                  color: ColorsManager.primaryColor.withValues(alpha: 0.82),
                ),
                SizedBox(width: AppSizes.w(5)),
                Text(
                  '968+',
                  style: TextStyle(
                    color: ColorsManager.primaryColor,
                    fontSize: AppSizes.sp(12),
                    fontFamily: 'Alyamama',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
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
        enabledBorder: fieldBorder,
        focusedBorder: focusedBorder,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(color: errorColor, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
          borderSide: BorderSide(color: borderColor.withValues(alpha: 0.7)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.enterPhoneNumber;
        }

        if (value.length != 9) {
          return l10n.phoneNumberNineDigits;
        }

        return null;
      },
    );
  }
}

class OmanPhoneTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const OmanPhoneTextField({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text(
            "+968",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            width: 1,
            height: 24,
            color: const Color(0xFFE8E8E8),
          ),

          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextFormField(
                controller: controller,
                enabled: enabled,
                keyboardType: TextInputType.phone,
                textAlign: TextAlign.left,
                maxLength: 8,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: const InputDecoration(
                  hintText: "90000001",
                  border: InputBorder.none,
                  counterText: "",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.enterPhoneNumber;
                  }

                  if (value.length != 8) {
                    return l10n.phoneNumberEightDigits;
                  }

                  if (!RegExp(r'^[789]').hasMatch(value)) {
                    return l10n.phoneNumberStart789;
                  }

                  return null;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
