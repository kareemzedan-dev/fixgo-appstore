import 'package:flutter/material.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/entities/package_entity.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/manager/subscription/subscription_state.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/widgets/account_plan_card.dart';
import 'package:fixgo/features/home/presentation/tabs/account/presentation/widgets/account_plans_states.dart';

class AccountPlansContent extends StatelessWidget {
  const AccountPlansContent({
    required this.state,
    required this.onRetry,
    required this.onRefresh,
    required this.onPlanTap,
    super.key,
  });

  final SubscriptionState state;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final ValueChanged<PackageEntity> onPlanTap;

  @override
  Widget build(BuildContext context) {
    if (state is SubscriptionLoading) {
      return const AccountPlansLoadingState();
    }
    if (state is SubscriptionLoaded) {
      final package = (state as SubscriptionLoaded).package;
      return Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          color: const Color(0xFF160B48),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              AccountPlanCard(
                package: package,
                onTap: () => onPlanTap(package),
              ),
            ],
          ),
        ),
      );
    }
    if (state is SubscriptionError) {
      return AccountPlansErrorState(
        message: (state as SubscriptionError).message,
        onRetry: onRetry,
      );
    }
    return const AccountPlansEmptyState();
  }
}
