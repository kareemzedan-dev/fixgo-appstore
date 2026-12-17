import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/home_slider_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/filter_view.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/home_offers_section.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/home_service_categories_section.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/search_and_filter.dart';
import 'package:fixgo/features/home/presentation/widgets/home_header.dart';
import 'package:fixgo/l10n/app_localizations.dart';

import '../../../../../../offers/presentation/manager/offers_cubit/offers_cubit.dart';
import '../../../../../../offers/presentation/manager/offers_cubit/offers_state.dart';

class HomeTabViewBody extends StatelessWidget {
  const HomeTabViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final pageColor = isDark
        ? const Color(0xFF0B1220)
        : const Color(0xFFF3F6FA);
    final userCity =
        context
            .read<AppSessionCubit>()
            .currentUser
            ?.city
            ?.trim()
            .toLowerCase() ??
        '';

    return SingleChildScrollView(
      child: Container(
        color: pageColor,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppSizes.r(30)),
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [Color(0xFF09152B), Color(0xFF102849)]
                              : const [
                                  ColorsManager.primaryColor,
                                  Color(0xFF123A77),
                                ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -AppSizes.h(56),
                    right: -AppSizes.w(24),
                    child: Container(
                      width: AppSizes.w(190),
                      height: AppSizes.w(190),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.035),
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSizes.h(54),
                    right: AppSizes.w(92),
                    child: Container(
                      width: AppSizes.w(72),
                      height: AppSizes.w(72),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorsManager.secondaryColor.withValues(
                          alpha: 0.1,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      const HomeHeader(onDarkBackground: true),
                      SearchAndFilter(
                        onSearch: (query) => _openSearch(context, query),
                        onFilter: () => _openFilter(context),
                        onBrandBackground: true,
                      ),
                      SizedBox(height: AppSizes.h(20)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSizes.h(20)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.w(12)),
              child: HomeSliderView(),
            ),
            SizedBox(height: AppSizes.h(26)),

            HomeServiceCategoriesSection(
              onShowAll: () => _openRoute(context, '/home/services'),
              onCategorySelected: (category) {
                final encodedCategory = Uri.encodeComponent(category);
                _openRoute(
                  context,
                  '/service-category-details/$encodedCategory',
                );
              },
            ),

            SizedBox(height: AppSizes.h(24)),

            Container(
              margin: EdgeInsets.symmetric(horizontal: AppSizes.w(12)),
              padding: EdgeInsets.symmetric(vertical: AppSizes.h(16)),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSizes.r(24)),
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.04),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.12 : 0.035,
                    ),
                    blurRadius: AppSizes.r(18),
                    offset: Offset(0, AppSizes.h(7)),
                  ),
                ],
              ),
              child: BlocBuilder<OffersCubit, OffersState>(
                // Only this section's data: following, favorites, similar
                // offers etc. no longer rebuild the home lists.
                buildWhen: (previous, current) =>
                    previous.nearbyOffers != current.nearbyOffers ||
                    previous.nearbyOffersOriginal !=
                        current.nearbyOffersOriginal ||
                    previous.isLoading != current.isLoading,
                builder: (context, state) {
                  final l10n = AppLocalizations.of(context);
                  return HomeOffersSection(
                    title: l10n.nearbyServices,
                    emptyMessage: l10n.noNearbyServices,
                    offers: state.nearbyOffers,
                    isLoading: state.isLoading,
                    centerLoading: true,
                    userCity: userCity,
                    onShowAll: () => _openOffers(
                      context,
                      route: '/all-services/nearby',
                      title: l10n.nearbyServices,
                      offers: state.nearbyOffersOriginal,
                      isNear: true,
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: AppSizes.h(18)),

            Container(
              margin: EdgeInsets.symmetric(horizontal: AppSizes.w(12)),
              padding: EdgeInsets.symmetric(vertical: AppSizes.h(16)),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSizes.r(24)),
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.04),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.12 : 0.035,
                    ),
                    blurRadius: AppSizes.r(18),
                    offset: Offset(0, AppSizes.h(7)),
                  ),
                ],
              ),
              child: BlocBuilder<OffersCubit, OffersState>(
                buildWhen: (previous, current) =>
                    previous.recommendedOffers != current.recommendedOffers ||
                    previous.recommendedOffersOriginal !=
                        current.recommendedOffersOriginal ||
                    previous.isLoading != current.isLoading,
                builder: (context, state) {
                  final l10n = AppLocalizations.of(context);
                  return HomeOffersSection(
                    title: l10n.recommendedServices,
                    emptyMessage: l10n.noRecommendedServices,
                    offers: state.recommendedOffers,
                    isLoading: state.isLoading,
                    centerLoading: false,
                    userCity: userCity,
                    onShowAll: () => _openOffers(
                      context,
                      route: '/all-services/recommended',
                      title: l10n.recommendedServices,
                      offers: state.recommendedOffersOriginal,
                      isNear: false,
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: AppSizes.h(32)),
          ],
        ),
      ),
    );
  }

  void _openSearch(BuildContext context, String query) {
    if (kIsWeb) {
      context.go('/search', extra: query);
    } else {
      context.push('/search', extra: query);
    }
  }

  Future<void> _openFilter(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const FilterView()),
    );
    if (result == null || !context.mounted) return;

    print(result);
    context.read<OffersCubit>().applyFilter(
      category: result['category'],
      service: result['service'],
      minRating: result['ratingStart'],
      maxRating: result['ratingEnd'],
      minExperience: result['experienceStart'].toInt(),
      maxExperience: result['experienceEnd'].toInt(),
      minDistance: result['distanceStart'],
      maxDistance: result['distanceEnd'],
    );
  }

  void _openRoute(BuildContext context, String route) {
    if (kIsWeb) {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  void _openOffers(
    BuildContext context, {
    required String route,
    required String title,
    required Object offers,
    required bool isNear,
  }) {
    final data = {'title': title, 'offers': offers, 'isNear': isNear};
    if (kIsWeb) {
      context.go(route, extra: data);
    } else {
      context.push(route, extra: data);
    }
  }
}
