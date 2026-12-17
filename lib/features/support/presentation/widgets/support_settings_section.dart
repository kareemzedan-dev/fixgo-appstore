import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/widgets/settings_section.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/widgets/settings_tile.dart';
import 'package:fixgo/l10n/app_localizations.dart';

import '../manager/support_phone_cubit.dart';
import '../manager/support_phone_state.dart';
import '../utils/support_contact_launcher.dart';
import 'support_contact_sheet.dart';

/// The account "Support" section: help/FAQ, plus a technical-support item
/// that is shown only while a support phone is configured in Firestore.
class SupportSettingsSection extends StatelessWidget {
  const SupportSettingsSection({required this.onHelpTap, super.key});

  final VoidCallback onHelpTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<SupportPhoneCubit, SupportPhoneState>(
      builder: (context, state) {
        return SettingsSection(
          items: [
            SettingsItem(
              title: l10n.helpAndSupport,
              subtitle: l10n.helpAndSupportSubtitle,
              icon: AssetsManager.settings7,
              onTap: onHelpTap,
            ),
            if (state is SupportPhoneAvailable)
              SettingsItem(
                title: l10n.technicalSupport,
                // Isolated as LTR so "+" stays in front in Arabic.
                subtitle: SupportContactLauncher.ltr(state.phone),
                icon: AssetsManager.call,
                onTap: () => showSupportContactSheet(context, state.phone),
              ),
          ],
        );
      },
    );
  }
}
