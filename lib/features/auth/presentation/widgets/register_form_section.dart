import 'package:flutter/material.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/auth/presentation/widgets/phone_text_field.dart';
import 'package:fixgo/features/auth/presentation/widgets/worker_extra_fields.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class RegisterFormSection extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final bool isWorker;
  final String? selectedService;
  final String? selectedCategory;
  final String? selectedYears;
  final List<String> yearsList;
  final ValueChanged<String?> onServiceChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onYearsChanged;
  final ValueChanged<bool> onCompanyChanged;

  final bool isCompany;

  const RegisterFormSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.passwordController,
    required this.isWorker,
    required this.selectedService,
    required this.selectedCategory,
    required this.selectedYears,
    required this.yearsList,
    required this.onServiceChanged,
    required this.onCategoryChanged,
    required this.onYearsChanged,
    required this.onCompanyChanged,
    required this.isCompany,
  });

  @override
  State<RegisterFormSection> createState() => _RegisterFormSectionState();
}

class _RegisterFormSectionState extends State<RegisterFormSection> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isWorker) ...[
          Text(
            l10n.accountType,
            style: TextStyle(
              fontSize: AppSizes.sp(15),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSizes.h(8)),
          Container(
            padding: EdgeInsets.all(AppSizes.w(4)),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0F1),
              borderRadius: BorderRadius.circular(AppSizes.r(16)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : const Color(0xFFE8E8E8),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _AccountTypeOption(
                    title: l10n.freelancer,
                    icon: Icons.person_outline_rounded,
                    isSelected: !widget.isCompany,
                    onTap: () => widget.onCompanyChanged(false),
                  ),
                ),
                Expanded(
                  child: _AccountTypeOption(
                    title: l10n.company,
                    icon: Icons.business_outlined,
                    isSelected: widget.isCompany,
                    onTap: () => widget.onCompanyChanged(true),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h(20)),
        ],
        SizedBox(
          width: 335,
          child: Text(
            l10n.username,
            style: TextStyle(
              fontSize: AppSizes.sp(16),
              fontWeight: FontWeight.w400,
              height: 1.60,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _RegisterInputField(
          hintText: l10n.enterYourName,
          controller: widget.nameController,
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 16),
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
        const SizedBox(height: 8),
        PhoneTextField(controller: widget.phoneController),
        const SizedBox(height: 16),
        _RegisterInputField(
          hintText: l10n.password,
          controller: widget.passwordController,
          icon: Icons.lock_outline_rounded,
          obscureText: true,
        ),

        if (widget.isWorker) ...[
          const SizedBox(height: 20),
          WorkerExtraFields(
            selectedService: widget.selectedService,
            selectedCategory: widget.selectedCategory,
            selectedYears: widget.selectedYears,
            services: widget.selectedCategory == null
                ? []
                : ServiceCategories.getServiceIdsByCategory(
                    widget.selectedCategory!,
                  ),
            categories: ServiceCategories.mainCategoryIds,
            yearsList: widget.yearsList,
            onServiceChanged: widget.onServiceChanged,
            onCategoryChanged: widget.onCategoryChanged,
            onYearsChanged: widget.onYearsChanged,
          ),
        ],
      ],
    );
  }
}

class _AccountTypeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeOption({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? ColorsManager.secondaryColor : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSizes.r(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r(12)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSizes.h(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: AppSizes.w(18),
                color: isSelected ? Colors.white : ColorsManager.darkGrey,
              ),
              SizedBox(width: AppSizes.w(6)),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                    fontSize: AppSizes.sp(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterInputField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;

  const _RegisterInputField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
  });

  @override
  State<_RegisterInputField> createState() => _RegisterInputFieldState();
}

class _RegisterInputFieldState extends State<_RegisterInputField> {
  late bool _isObscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFE4E8EF);
    final borderRadius = BorderRadius.circular(AppSizes.r(16));

    return TextField(
      controller: widget.controller,
      obscureText: _isObscured,
      textAlign: TextAlign.right,
      textAlignVertical: TextAlignVertical.center,
      cursorColor: ColorsManager.primaryColor,
      style: TextStyle(
        fontSize: AppSizes.sp(14),
        fontWeight: FontWeight.w600,
        height: 1.6,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: Icon(
          widget.icon,
          size: AppSizes.w(20),
          color: ColorsManager.primaryColor.withValues(alpha: 0.72),
        ),
        suffixIcon: widget.obscureText
            ? IconButton(
                onPressed: () => setState(() => _isObscured = !_isObscured),
                color: ColorsManager.darkGrey,
                icon: Icon(
                  _isObscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: AppSizes.w(20),
                ),
              )
            : null,
        hintStyle: TextStyle(
          color: ColorsManager.darkGrey.withValues(alpha: 0.8),
          fontSize: AppSizes.sp(12),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFAFBFD),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.w(16),
          vertical: AppSizes.h(17),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(
            color: ColorsManager.primaryColor.withValues(alpha: 0.8),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
