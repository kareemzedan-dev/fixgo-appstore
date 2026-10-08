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
    final itemColor = isDark
        ? Colors.white.withValues(alpha: 0.58)
        : ColorsManager.darkGrey;

    return BottomAppBar(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: AppSizes.w(6),
      elevation: 0,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: AppSizes.h(64),
        child: Row(
          children: [
            for (var index = 0; index < 2; index++)
              Expanded(
                child: _NavItem(
                  icon: items[index].icon,
                  label: items[index].label,
                  active: currentIndex == index,
                  inactiveColor: itemColor,
                  onTap: () => onTap(index),
                ),
              ),
            SizedBox(width: AppSizes.w(56)),
            for (var index = 2; index < 4; index++)
              Expanded(
                child: _NavItem(
                  icon: items[index].icon,
                  label: items[index].label,
                  active: currentIndex == index,
                  inactiveColor: itemColor,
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
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? Colors.white : ColorsManager.primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                icon,
                width: AppSizes.w(19),
                height: AppSizes.h(19),
                colorFilter: ColorFilter.mode(
                  active ? activeColor : inactiveColor,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(height: AppSizes.h(3)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.sp(10),
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
