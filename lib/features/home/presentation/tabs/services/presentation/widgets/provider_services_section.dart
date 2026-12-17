import 'package:flutter/material.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/features/offers/domain/entities/offer_entity.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class ProviderServicesSection extends StatelessWidget {
  final List<OfferEntity> services;
  final ValueChanged<OfferEntity> onServiceTap;

  const ProviderServicesSection({
    super.key,
    required this.services,
    required this.onServiceTap,
  });

  /// The offer's own service; the provider's registration profession is only
  /// a fallback for old offers saved without one.
  static String _serviceOf(OfferEntity service) =>
      service.serviceCategory.trim().isNotEmpty
      ? service.serviceCategory
      : (service.profession ?? "");

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppLocalizations.of(context).servicesProvided,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(height: AppSizes.h(20)),
          Expanded(
            child: services.isEmpty
                ? Center(child: Text(AppLocalizations.of(context).noServices))
                : ListView.builder(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return InkWell(
                        onTap: () => onServiceTap(service),
                        child: Container(
                          margin: EdgeInsets.only(bottom: AppSizes.h(12)),
                          padding: EdgeInsets.all(AppSizes.p12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  service.imageUrl,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.image_outlined),
                                  ),
                                ),
                              ),
                              SizedBox(width: AppSizes.w(16)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ServiceCategories.serviceLabelFor(
                                        _serviceOf(service),
                                        arabic:
                                            AppLocalizations.of(
                                              context,
                                            ).localeName ==
                                            'ar',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: ColorsManager.secondaryColor,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.orange,
                                          size: 16,
                                        ),
                                        Text(
                                          service.averageRating.toStringAsFixed(
                                            1,
                                          ),
                                        ),
                                        SizedBox(width: AppSizes.w(16)),
                                        Row(
                                          children: [
                                            Image.asset(
                                              AssetsManager.experience,
                                              height: 14,
                                              width: 14,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).yearValue(
                                                service.yearsOfExperience,
                                              ),
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Text(
                                      service.title.trim().isNotEmpty
                                          ? service.title
                                          : service.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
