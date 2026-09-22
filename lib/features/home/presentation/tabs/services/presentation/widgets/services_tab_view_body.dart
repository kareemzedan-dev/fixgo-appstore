import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/models/service_model.dart';
import 'package:fixgo/features/home/presentation/tabs/home/presentation/widgets/search_and_filter.dart';
import 'package:fixgo/features/home/presentation/tabs/services/presentation/widgets/services_section.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class ServicesTabViewBody extends StatelessWidget {
  const ServicesTabViewBody({super.key});

  void _openMoreServices(BuildContext context, String type) {
    final route = '/more-services/$type';
    if (kIsWeb) {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    ServiceModel service(String title, String categoryId, String image) =>
        ServiceModel(title: title, categoryId: categoryId, image: image);
    String serviceLabel(String category) =>
        ServiceCategories.labelFor(category, arabic: isArabic);

    final maintenance = [
      service(l10n.airConditioning, 'مكيفات', AssetsManager.service1),
      service(l10n.carpentry, 'نجارة', AssetsManager.service2),
      service(l10n.painting, 'دهانات', AssetsManager.service3),
      service(l10n.plumbing, 'سباكة', AssetsManager.service4),
      service(l10n.electricity, 'كهرباء', AssetsManager.service5),
      service(l10n.blacksmithing, 'حدادة', AssetsManager.service6),
      service(l10n.finishing, 'تشطيب', AssetsManager.service15),
      service(l10n.homeAppliances, 'أجهزة منزلية', AssetsManager.service9),
      service(l10n.washingMachines, 'غسالات', AssetsManager.service10),
      service(
        serviceLabel('صيانة سخانات'),
        'صيانة سخانات',
        AssetsManager.service11,
      ),
      service(serviceLabel('ألوميتال'), 'ألوميتال', AssetsManager.service12),
      service(serviceLabel('عزل أسطح'), 'عزل أسطح', AssetsManager.service13),
      service(
        serviceLabel('تركيب كاميرات'),
        'تركيب كاميرات',
        AssetsManager.service14,
      ),
    ];
    final construction = [
      service(l10n.painting, 'دهانات', AssetsManager.service3),
      service(l10n.ceramic, 'سيراميك', AssetsManager.service7),
      service(l10n.gypsumBoard, 'جبس بورد', AssetsManager.service29),
      service(l10n.kitchens, 'مطابخ', AssetsManager.service8),
      service(l10n.parquet, 'باركيه', AssetsManager.service16),
      service(l10n.constructionWork, 'أعمال بناء', AssetsManager.service17),
      service(l10n.decor, 'ديكور', AssetsManager.service18),
    ];
    final cleaning = [
      service(l10n.homes, 'منازل', AssetsManager.service19),
      service(l10n.offices, 'مكاتب', AssetsManager.service20),
      service(l10n.carpets, 'سجاد', AssetsManager.service21),
      service(l10n.tanks, 'خزانات', AssetsManager.service22),
      service(l10n.glassFacades, 'واجهات زجاج', AssetsManager.service23),
      service(
        serviceLabel('مكافحة حشرات'),
        'مكافحة حشرات',
        AssetsManager.service24,
      ),
    ];
    final gardening = [
      service(
        serviceLabel('حدائق وزراعة'),
        'حدائق وزراعة',
        AssetsManager.service28,
      ),
    ];

    return ListView(
      children: [
        SearchAndFilter(onSearch: (_) {}, onFilter: () {}, showfiler: false),
        SizedBox(height: AppSizes.p16),
        ServicesSection(
          title: l10n.homeMaintenanceServices,
          services: maintenance,
          onViewAll: () => _openMoreServices(context, 'home-maintenance'),
        ),
        ServicesSection(
          title: l10n.finishingConstructionServices,
          services: construction,
          onViewAll: () => _openMoreServices(context, 'construction'),
        ),
        ServicesSection(
          title: l10n.cleaningServices,
          services: cleaning,
          onViewAll: () => _openMoreServices(context, 'cleaning'),
        ),
        ServicesSection(
          showOnViewAll: false,
          title: serviceLabel('خدمات الحدائق والزراعة'),
          services: gardening,
        ),
        ServicesSection(
          showOnViewAll: false,
          title: l10n.transportDeliveryServices,
          services: [
            service(l10n.furnitureMoving, 'نقل عفش', AssetsManager.service25),
            service(
              l10n.furnitureRelocation,
              'تحريك أثاث',
              AssetsManager.service26,
            ),
            service(l10n.orderDelivery, 'توصيل طلبات', AssetsManager.service27),
          ],
        ),
        // ServicesSection(
        //   showOnViewAll: false,
        //   title: l10n.administrativeServices,
        //   services: [
        //     service(l10n.governmentFollowUp, 'تعقيب', AssetsManager.service5),
        //     service(
        //       l10n.paperworkClearance,
        //       'تخليص أوراق',
        //       AssetsManager.service5,
        //     ),
        //     service(l10n.governmentServices, 'حكومية', AssetsManager.service5),
        //   ],
        // ),
      ],
    );
  }
}
