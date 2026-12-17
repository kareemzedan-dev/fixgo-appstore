import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/support/presentation/manager/support_phone_cubit.dart';
import 'package:fixgo/features/support/presentation/manager/support_phone_state.dart';
import 'package:fixgo/features/support/presentation/utils/support_contact_launcher.dart';

class ServiceDetailsReportButton extends StatelessWidget {
  const ServiceDetailsReportButton({Key? key}) : super(key: key);

  Future<void> _report(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final state = await context.read<SupportPhoneCubit>().resolvedState();
    if (!context.mounted) return;

    if (state is! SupportPhoneAvailable) {
      CustomTopMessage.show(
        context,
        message: l10n.supportUnavailable,
        type: MessageType.warning,
      );
      return;
    }

    final opened = await SupportContactLauncher.openWhatsApp(state.phone);
    if (!opened && context.mounted) {
      CustomTopMessage.show(
        context,
        message: l10n.supportContactFailed,
        type: MessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => _report(context),
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, AppSizes.h(54)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r(16)),
        ),
        side: const BorderSide(color: Color(0xFF1D3964)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.report_gmailerrorred_outlined,
            size: AppSizes.w(18),
            color: const Color(0xFF1D3964),
          ),
          SizedBox(width: AppSizes.w(8)),
          Text(
            AppLocalizations.of(context).reportService,
            style: TextStyle(
              color: ColorsManager.primaryColor,
              fontSize: AppSizes.sp(14),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
