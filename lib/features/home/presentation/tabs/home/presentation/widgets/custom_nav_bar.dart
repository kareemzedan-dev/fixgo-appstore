import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fixgo/core/utils/colors_manager.dart';

class NavItemModel {
  final String icon;
  final String label;

  NavItemModel({required this.icon, required this.label});
}

class CustomNavBar extends StatelessWidget {
  final List<NavItemModel> items;
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback onCenterTap;

  const CustomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.onCenterTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark
        ? const Color(0xFF101A2C)
        : ColorsManager.primaryColor;

    return BottomAppBar(
      color: barColor,
      shape: const CircularNotchedRectangle(),
      notchMargin: AppSizes.w(8),
      elevation: 12,
      padding: EdgeInsets.zero,
      // BottomAppBar defaults to a fixed 80px height; pass ours explicitly.
      height: AppSizes.h(76),
      child: SizedBox.expand(
        child: Row(
          children: [
            for (var index = 0; index < 2; index++)
              Expanded(
                child: _NavItem(
                  icon: items[index].icon,
                  label: items[index].label,
                  active: currentIndex == index,
                  onTap: () => onTap(index),
                ),
              ),
            SizedBox(width: AppSizes.w(64)),
            for (var index = 2; index < 4; index++)
              Expanded(
                child: _NavItem(
                  icon: items[index].icon,
                  label: items[index].label,
                  active: currentIndex == index,
                  onTap: () => onTap(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = Colors.white.withValues(alpha: active ? 1 : 0.68);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r(20)),
        splashColor: ColorsManager.secondaryColor.withValues(alpha: 0.18),
        highlightColor: Colors.white.withValues(alpha: 0.06),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.w(4),
            vertical: AppSizes.h(4),
          ),
          // Scale the icon + label down instead of overflowing when the
          // available height is tight (large text scale, short screens).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  width: AppSizes.w(42),
                  height: AppSizes.h(34),
                  decoration: BoxDecoration(
                    color: active
                        ? ColorsManager.secondaryColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSizes.r(18)),
                  ),
                  child: Center(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      scale: active ? 1.08 : 1,
                      child: SvgPicture.asset(
                        icon,
                        width: AppSizes.w(20),
                        height: AppSizes.h(20),
                        colorFilter: ColorFilter.mode(
                          Colors.white.withValues(alpha: active ? 1 : 0.78),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppSizes.h(5)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.sp(10),
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: labelColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
