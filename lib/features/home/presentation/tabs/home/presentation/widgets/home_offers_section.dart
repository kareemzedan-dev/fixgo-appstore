import 'package:fixgo/core/helper/calculate_distance.dart';
import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/worker_card.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/worker_shimmer_list_horizontal.dart';
import 'package:fixgo/features/offers/domain/entities/offer_entity.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class HomeOffersSection extends StatelessWidget {
  const HomeOffersSection({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.offers,
    required this.isLoading,
    required this.centerLoading,
    required this.userCity,
    required this.onShowAll,
  });

  final String title;
  final String emptyMessage;
  final List<OfferEntity> offers;
  final bool isLoading;
  final bool centerLoading;
  final String userCity;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // The cubit already picks nearby / same-city offers and removes ads.
    // Filtering again here by city name hid nearby offers just across a
    // city line, and an all-hidden list showed as a blank strip.
    final visibleOffers = offers.where((offer) => !offer.isSponsored).toList();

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
                  title,
                  style: TextStyle(
                    fontSize: AppSizes.sp(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Material(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : ColorsManager.primaryColor.withValues(alpha: 0.06),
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
                          AppLocalizations.of(context).showAll,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : ColorsManager.primaryColor,
                            fontSize: AppSizes.sp(11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: AppSizes.w(3)),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: isDark
                              ? Colors.white
                              : ColorsManager.primaryColor,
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
        if (isLoading && visibleOffers.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: centerLoading
                ? const Center(child: WorkerShimmerListHorizontal())
                : const WorkerShimmerListHorizontal(),
          )
        else if (visibleOffers.isEmpty)
          Padding(
            padding: EdgeInsets.all(AppSizes.w(24)),
            child: Center(
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.65),
                  fontSize: AppSizes.sp(13),
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              height: AppSizes.h(160),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: visibleOffers.length,
                itemBuilder: (context, index) {
                  final offer = visibleOffers[index];
                  return SizedBox(
                    width: AppSizes.w(320),
                    child: WorkerCard(
                      userId: offer.userId,
                      offerId: offer.id,
                      name: offer.title,
                      job: offer.profession ?? '',
                      rating: offer.averageRating,
                      experience: offer.yearsOfExperience.toString(),
                      // Without a saved location every distance is 0:
                      // show the offer's area instead of "0.0 km".
                      distance: offer.distance > 0
                          ? AppLocalizations.of(context).distanceKilometers(
                              formatKm(offer.distance),
                            )
                          : offer.location,
                      description: offer.description,
                      image: offer.imageUrl,
                    ),
                  );
                },
                separatorBuilder: (_, __) => SizedBox(width: AppSizes.p8),
              ),
            ),
          ),
      ],
    );
  }
}
