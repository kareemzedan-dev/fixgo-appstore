import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';

class RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = ColorsManager.primaryColor;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title. $subtitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.r(20)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            constraints: BoxConstraints(minHeight: AppSizes.h(116)),
            padding: EdgeInsets.all(AppSizes.w(16)),
            decoration: BoxDecoration(
              color: isSelected
                  ? selectedColor.withValues(alpha: isDark ? 0.20 : 0.055)
                  : Theme.of(context).colorScheme.surface,
              border: Border.all(
                color: isSelected
                    ? selectedColor
                    : isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : const Color(0xFFE8E8E8),
                width: isSelected ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(AppSizes.r(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.w(52),
                  height: AppSizes.w(52),
                  decoration: BoxDecoration(
                    color: selectedColor.withValues(
                      alpha: isSelected ? 0.12 : 0.07,
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.r(16)),
                  ),
                  child: Icon(icon, color: selectedColor, size: AppSizes.w(26)),
                ),
                SizedBox(width: AppSizes.w(14)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: AppSizes.sp(16),
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: AppSizes.h(4)),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.68),
                          fontSize: AppSizes.sp(12),
                          fontWeight: FontWeight.w400,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSizes.w(12)),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: AppSizes.w(24),
                  height: AppSizes.w(24),
                  decoration: BoxDecoration(
                    color: isSelected ? selectedColor : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? selectedColor
                          : ColorsManager.darkGrey.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check_rounded,
                          size: AppSizes.w(16),
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
