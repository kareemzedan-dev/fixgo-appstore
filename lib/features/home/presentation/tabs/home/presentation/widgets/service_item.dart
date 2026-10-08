import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';

class ServiceItem extends StatelessWidget {
  final String title;
  final String image;
  final VoidCallback? onTap;

  const ServiceItem({
    super.key,
    required this.title,
    required this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(AppSizes.r(18)),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFEDF0F4),
          ),
        ),
        padding: EdgeInsets.symmetric(
          vertical: AppSizes.h(12),
          horizontal: AppSizes.w(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSizes.w(62),
              height: AppSizes.w(62),
              decoration: BoxDecoration(
                color: ColorsManager.primaryColor.withValues(
                  alpha: isDark ? 0.14 : 0.055,
                ),
                borderRadius: BorderRadius.circular(AppSizes.r(18)),
              ),
              child: Center(
                child: Image.asset(
                  image,
                  height: AppSizes.w(48),
                  width: AppSizes.w(48),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: AppSizes.h(8)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.w(4)),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppSizes.sp(12),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
