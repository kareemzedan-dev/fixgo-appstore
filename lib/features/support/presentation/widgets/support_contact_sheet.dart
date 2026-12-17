import 'package:flutter/material.dart';
import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

import '../utils/support_contact_launcher.dart';

/// Shows the support number with "Call" and "WhatsApp" actions.
Future<void> showSupportContactSheet(BuildContext context, String phone) {
  return showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => _SupportContactSheet(phone: phone),
  );
}

class _SupportContactSheet extends StatelessWidget {
  const _SupportContactSheet({required this.phone});

  final String phone;

  Future<void> _run(
    BuildContext context,
    Future<bool> Function(String) action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final opened = await action(phone);
    if (!context.mounted) return;
    if (opened) {
      Navigator.pop(context);
    } else {
      CustomTopMessage.show(
        context,
        message: l10n.supportContactFailed,
        type: MessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : Colors.black;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSizes.h(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.technicalSupport,
              style: TextStyle(
                fontSize: AppSizes.sp(16),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: AppSizes.h(8)),
            Text(
              phone,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: AppSizes.sp(18),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: AppSizes.h(12)),
            ListTile(
              leading: Image.asset(
                AssetsManager.call,
                width: AppSizes.sp(24),
                height: AppSizes.sp(24),
                color: iconColor,
              ),
              title: Text(l10n.supportCall),
              onTap: () => _run(context, SupportContactLauncher.call),
            ),
            ListTile(
              leading: Image.asset(
                AssetsManager.whatsapp,
                width: AppSizes.sp(24),
                height: AppSizes.sp(24),
                // The original icon isn't visible on a light background.
                color: isDark ? null : Colors.black,
              ),
              title: Text(l10n.supportWhatsApp),
              onTap: () => _run(context, SupportContactLauncher.openWhatsApp),
            ),
          ],
        ),
      ),
    );
  }
}
