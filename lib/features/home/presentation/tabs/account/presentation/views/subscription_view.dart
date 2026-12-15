import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/session/app_session_state.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/entities/package_entity.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/manager/subscription/subscription_cubit.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/manager/subscription/subscription_state.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/views/payment_web_view.dart';
import 'package:fixgo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

DateTime addMonths(DateTime date, int months) {
  final targetMonth = date.month + months;
  final lastDayOfTargetMonth = DateTime(date.year, targetMonth + 1, 0).day;
  final targetDay = date.day > lastDayOfTargetMonth
      ? lastDayOfTargetMonth
      : date.day;

  return DateTime(
    date.year,
    targetMonth,
    targetDay,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
    date.microsecond,
  );
}

class SubscriptionView extends StatelessWidget {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SubscriptionCubit>()..fetchSubscription(),
      child: const _SubscriptionPage(),
    );
  }
}

class _SubscriptionPage extends StatefulWidget {
  const _SubscriptionPage();

  @override
  State<_SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<_SubscriptionPage>
    with WidgetsBindingObserver {
  bool _isStartingPayment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshSubscription();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshSubscription();
    }
  }

  Future<void> _refreshSubscription() async {
    try {
      await context.read<AppSessionCubit>().refreshSubscription();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<Map<String, dynamic>> _callPaymentFunction(
    String functionName, {
    Map<String, Object?> body = const {},
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Please sign in before starting a payment.');
    }
    final idToken = await user.getIdToken();
    if (idToken == null) {
      throw StateError('Could not verify your sign-in. Please sign in again.');
    }

    final projectId = Firebase.app().options.projectId;
    final response = await http.post(
      Uri.https('us-central1-$projectId.cloudfunctions.net', functionName),
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw StateError('The payment server returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        decoded['error']?.toString() ?? 'The payment request failed.',
      );
    }
    return decoded;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AppSessionCubit, AppSessionState>(
      builder: (context, sessionState) {
        final subscription = sessionState is AppSessionAuthenticated
            ? sessionState.subscription
            : null;
        final accountType = sessionState is AppSessionAuthenticated
            ? sessionState.user.type
            : null;

        return BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, state) {
            final package = state is SubscriptionLoaded ? state.package : null;
            final isLoading =
                state is SubscriptionInitial || state is SubscriptionLoading;
            final errorMessage = state is SubscriptionError
                ? state.message
                : null;
            final price = package == null
                ? null
                : accountType == 'company'
                ? package.companyPrice
                : package.freelancerPrice;

            return Scaffold(
              appBar: AppBar(title: Text(l10n.subscription), centerTitle: true),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _SubscriptionHero(subscription: subscription),
                                const SizedBox(height: 20),
                                _SubscriptionDetails(
                                  subscription: subscription,
                                ),
                                const SizedBox(height: 16),
                                _MonthlyPlanCard(
                                  price: price,
                                  isLoading: isLoading,
                                  errorMessage: errorMessage,
                                  onRetry: () => context
                                      .read<SubscriptionCubit>()
                                      .fetchSubscription(),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isStartingPayment
                                  ? null
                                  : () async {
                                      final navigator = Navigator.of(context);
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      setState(() => _isStartingPayment = true);
                                      try {
                                        final checkout =
                                            await _callPaymentFunction(
                                              'createThawaniCheckout',
                                            );
                                        final checkoutUrl =
                                            checkout['checkoutUrl'];
                                        final sessionId = checkout['sessionId'];
                                        if (checkoutUrl is! String ||
                                            checkoutUrl.isEmpty ||
                                            sessionId is! String ||
                                            sessionId.isEmpty) {
                                          throw StateError(
                                            'The payment server returned an invalid checkout session.',
                                          );
                                        }

                                        if (!mounted) return;
                                        final paymentConfirmed = await navigator
                                            .push<bool>(
                                              MaterialPageRoute(
                                                builder: (_) => PaymentWebView(
                                                  url: checkoutUrl,
                                                  onPaymentSuccess: () async {
                                                    final result =
                                                        await _callPaymentFunction(
                                                          'confirmThawaniPayment',
                                                          body: {
                                                            'sessionId':
                                                                sessionId,
                                                          },
                                                        );
                                                    return result['paid'] ==
                                                        true;
                                                  },
                                                ),
                                              ),
                                            );

                                        if (paymentConfirmed == true) {
                                          await _refreshSubscription();
                                          if (!mounted) return;
                                          messenger.showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.subscriptionActive,
                                              ),
                                            ),
                                          );
                                        }
                                      } catch (error) {
                                        if (mounted) {
                                          messenger.showSnackBar(
                                            SnackBar(
                                              content: Text(error.toString()),
                                            ),
                                          );
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(
                                            () => _isStartingPayment = false,
                                          );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.autorenew_rounded),
                              label: Text(l10n.subscriptionRenewButton),
                              style: FilledButton.styleFrom(
                                backgroundColor: ColorsManager.primaryColor,
                                foregroundColor: ColorsManager.white,
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _requestRenewal(
    BuildContext context, {
    required String? accountType,
    required SubscriptionEntity? subscription,
  }) async {
    final l10n = AppLocalizations.of(context);
    final accountTypeLabel = accountType == 'company'
        ? l10n.company
        : l10n.freelancer;
    final expiry = subscription == null
        ? l10n.unspecified
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(subscription.endDate);
    final uri = Uri.https('wa.me', '/201068331194', {
      'text': l10n.subscriptionRenewalMessage(accountTypeLabel, expiry),
    });

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.cannotOpenWhatsApp)));
    }
  }
}

class _SubscriptionHero extends StatelessWidget {
  const _SubscriptionHero({required this.subscription});

  final SubscriptionEntity? subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isCurrent = _isCurrentSubscription(subscription);
    final statusLabel = _subscriptionStatusLabel(l10n, subscription, isCurrent);
    final statusColor = isCurrent
        ? ColorsManager.primaryColor
        : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [ColorsManager.primaryColor, ColorsManager.info],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: Image.asset(AssetsManager.payment),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.subscriptionOverview,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: ColorsManager.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: ColorsManager.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              statusLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionDetails extends StatelessWidget {
  const _SubscriptionDetails({required this.subscription});

  final SubscriptionEntity? subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isCurrent = _isCurrentSubscription(subscription);
    final type = _subscriptionStatusLabel(l10n, subscription, isCurrent);
    final endDate = subscription?.endDate;
    final expiry = endDate == null
        ? l10n.unspecified
        : MaterialLocalizations.of(context).formatMediumDate(endDate);

    return _SectionCard(
      title: l10n.subscriptionDetails,
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.workspace_premium_sharp,
            label: l10n.subscriptionType,
            value: type,
            valueColor: isCurrent
                ? ColorsManager.primaryColor
                : theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.event_outlined,
            label: l10n.expiryDate,
            value: expiry,
          ),
        ],
      ),
    );
  }
}

class _MonthlyPlanCard extends StatelessWidget {
  const _MonthlyPlanCard({
    required this.price,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  final String? price;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return _SectionCard(
      title: l10n.paymentPolicyMonthlyTitle,
      subtitle: l10n.subscriptionBillingSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else if (errorMessage != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.genericError,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                TextButton(onPressed: onRetry, child: Text(l10n.retry)),
              ],
            )
          else
            Text(
              price == null || price!.isEmpty
                  ? l10n.unspecified
                  : l10n.priceInRiyals(price!),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: ColorsManager.primaryColor,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: ColorsManager.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: valueColor ?? theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

bool _isCurrentSubscription(SubscriptionEntity? subscription) {
  return subscription != null &&
      subscription.endDate.isAfter(DateTime.now()) &&
      subscription.status != SubscriptionStatus.expired;
}

String _subscriptionStatusLabel(
  AppLocalizations l10n,
  SubscriptionEntity? subscription,
  bool isCurrent,
) {
  if (isCurrent && subscription?.status == SubscriptionStatus.trial) {
    return l10n.subscriptionTrial;
  }
  if (isCurrent && subscription?.status == SubscriptionStatus.active) {
    return l10n.subscriptionActive;
  }
  return l10n.subscriptionInactive;
}
