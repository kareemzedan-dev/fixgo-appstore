import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/manager/subscription/subscription_cubit.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/manager/subscription/subscription_state.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionView extends StatelessWidget {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SubscriptionCubit>()..fetchSubscription(),
      child: BlocConsumer<SubscriptionCubit, SubscriptionState>(
        listener: (context, state) {},
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);

          return Scaffold(
            appBar: AppBar(title: Text(l10n.subscription)),
            body: switch (state) {
              SubscriptionLoaded(:final package) => _SubscriptionContent(
                price:
                    context.read<AppSessionCubit>().currentUser?.type ==
                        'company'
                    ? package.companyPrice
                    : package.freelancerPrice,
              ),
              SubscriptionError(:final message) => _SubscriptionError(
                message: message,
                onRetry: () =>
                    context.read<SubscriptionCubit>().fetchSubscription(),
              ),
              _ => const Center(
                child: SizedBox.square(
                  dimension: 32,
                  child: CircularProgressIndicator(
                    color: ColorsManager.primaryColor,
                    strokeWidth: 3,
                  ),
                ),
              ),
            },
          );
        },
      ),
    );
  }
}

class _SubscriptionContent extends StatelessWidget {
  const _SubscriptionContent({required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final displayPrice = price.isEmpty ? l10n.free : l10n.priceInRiyals(price);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: AppSizes.w(250),
                        height: AppSizes.h(250),
                        decoration: BoxDecoration(
                          color: ColorsManager.primaryColor.withValues(
                            alpha: 0.0,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 8,
                              offset: Offset(0, 5),
                              color: ColorsManager.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Image.asset(
                          AssetsManager.payment,
                          height: AppSizes.h(200),
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.paymentPolicyMonthlyTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.subscriptionBillingSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 30,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [
                              ColorsManager.primaryColor,
                              ColorsManager.info,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: ColorsManager.primaryColor.withValues(
                                alpha: 0.18,
                              ),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 36,
                              height: 3,
                              decoration: BoxDecoration(
                                color: ColorsManager.secondaryColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              displayPrice,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.displayMedium?.copyWith(
                                color: ColorsManager.white,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.credit_card_rounded),
                  label: Text(l10n.subscribeNow),
                  style: FilledButton.styleFrom(
                    disabledBackgroundColor: ColorsManager.primaryColor,
                    disabledForegroundColor: ColorsManager.white,
                    minimumSize: const Size.fromHeight(56),
                    elevation: 3,
                    shadowColor: ColorsManager.primaryColor.withValues(
                      alpha: 0.18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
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

class _SubscriptionError extends StatelessWidget {
  const _SubscriptionError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: ColorsManager.secondaryColor.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.error_outline_rounded,
                color: ColorsManager.secondaryColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.genericError,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.primaryColor,
                foregroundColor: ColorsManager.white,
                minimumSize: const Size(120, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
