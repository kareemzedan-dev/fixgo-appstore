import 'package:flutter/material.dart';
import 'package:fixgo/core/components/custom_app_bar.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class PaymentPolicyView extends StatelessWidget {
  const PaymentPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.paymentPolicyTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _PolicyIntro(
            title: l10n.paymentPolicyIntroTitle,
            description: l10n.paymentPolicyIntroDescription,
          ),
          const SizedBox(height: 12),
          _PolicySection(
            number: '01',
            title: l10n.paymentPolicyMonthlyTitle,
            children: [
              l10n.paymentPolicyMonthlyProviders,
              l10n.paymentPolicyMonthlyCategories,
            ],
          ),
          _PolicySection(
            number: '02',
            title: l10n.paymentPolicyTrialTitle,
            children: [l10n.paymentPolicyTrialDescription],
          ),
          _PolicySection(
            number: '03',
            title: l10n.paymentPolicyNonPaymentTitle,
            children: [
              l10n.paymentPolicyNonPaymentHidden,
              l10n.paymentPolicyNonPaymentRequests,
              l10n.paymentPolicyNonPaymentUntilPaid,
            ],
          ),
          _PolicySection(
            number: '04',
            title: l10n.paymentPolicyReactivationTitle,
            children: [l10n.paymentPolicyReactivationDescription],
          ),
          _PolicySection(
            number: '05',
            title: l10n.paymentPolicyDuplicateTitle,
            children: [
              l10n.paymentPolicyDuplicateDescription,
              l10n.paymentPolicyDuplicateSupport,
            ],
          ),
        ],
      ),
    );
  }
}

class _PolicyIntro extends StatelessWidget {
  final String title;
  final String description;

  const _PolicyIntro({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.6)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String number;
  final String title;
  final List<String> children;

  const _PolicySection({
    required this.number,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                number,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Icon(Icons.circle, size: 6, color: primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
