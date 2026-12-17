import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/constants/service_images.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/features/offers/presentation/manager/offers_cubit/offers_cubit.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/models/service_model.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class HomeServiceCategoriesSection extends StatelessWidget {
  const HomeServiceCategoriesSection({
    super.key,
    required this.onShowAll,
    required this.onCategorySelected,
  });

  final VoidCallback onShowAll;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    // "الأكثر طلباً": the 6 services with the most active offers right now
    // (from the offers the home screen already loaded), topped up with
    // common services while there are few offers. Only rebuilds when the
    // offers change.
    final allOffers = context.select(
      (OffersCubit cubit) => cubit.state.allOffers,
    );
    final topServices = ServiceCategories.popularServices(
      allOffers.map((offer) => offer.serviceCategory),
      limit: 6,
    );
    final services = [
      for (final service in topServices)
        ServiceModel(
          title: ServiceCategories.serviceLabelFor(service, arabic: isArabic),
          image: ServiceImages.of(service),
          onTap: () => onCategorySelected(service),
        ),
    ];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.w(16)),
          child: Row(
            children: [
              Container(
                width: AppSizes.w(3),
                height: AppSizes.h(22),
                decoration: BoxDecoration(
                  color: ColorsManager.secondaryColor,
                  borderRadius: BorderRadius.circular(AppSizes.r(4)),
                ),
              ),
              SizedBox(width: AppSizes.w(9)),
              Expanded(
                child: Text(
                  l10n.mostRequestedServices,
                  style: TextStyle(
                    fontSize: AppSizes.sp(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Material(
                color: ColorsManager.primaryColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppSizes.r(12)),
                child: InkWell(
                  onTap: onShowAll,
                  borderRadius: BorderRadius.circular(AppSizes.r(12)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.w(10),
                      vertical: AppSizes.h(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.showAll,
                          style: TextStyle(
                            color: ColorsManager.primaryColor,
                            fontSize: AppSizes.sp(11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: AppSizes.w(3)),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: ColorsManager.primaryColor,
                          size: AppSizes.w(14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSizes.h(12)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.w(16)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spacing = AppSizes.w(10);
              final tileWidth = (constraints.maxWidth - spacing) / 2;

              return Wrap(
                spacing: spacing,
                runSpacing: AppSizes.h(10),
                children: [
                  for (final service in services)
                    SizedBox(
                      width: tileWidth,
                      height: AppSizes.h(72),
                      child: _HomeCategoryTile(
                        service: service,
                        onTap: service.onTap,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HomeCategoryTile extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback? onTap;

  const _HomeCategoryTile({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      borderRadius: BorderRadius.circular(AppSizes.r(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r(16)),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.w(10)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r(16)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xFFE9EDF2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.w(46),
                height: AppSizes.w(46),
                decoration: BoxDecoration(
                  color: ColorsManager.primaryColor.withValues(
                    alpha: isDark ? 0.16 : 0.06,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.r(13)),
                ),
                child: Center(
                  child: Image.asset(
                    service.image,
                    width: AppSizes.w(34),
                    height: AppSizes.w(34),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(width: AppSizes.w(9)),
              Expanded(
                child: Text(
                  service.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.sp(12),
                    fontWeight: FontWeight.w600,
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
