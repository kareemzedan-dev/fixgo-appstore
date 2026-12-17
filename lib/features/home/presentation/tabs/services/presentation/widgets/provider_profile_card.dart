import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class ProviderProfileCard extends StatelessWidget {
  final Map provider;
  final double averageRating;
  final int ratingsCount;

  const ProviderProfileCard({
    super.key,
    required this.provider,
    required this.averageRating,
    required this.ratingsCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final location = [provider['district'], provider['city']]
        .where((e) => e != null && e.toString().trim().isNotEmpty)
        .join(AppLocalizations.of(context).addressSeparator);

    return Container(
      margin: EdgeInsets.symmetric(vertical: AppSizes.p12),
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: AppSizes.w(100),
            height: AppSizes.w(100),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primary.withValues(alpha: 0.12),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: ClipOval(
              child:
                  provider["imageUrl"] != null &&
                      provider["imageUrl"].toString().isNotEmpty
                  ? Image.network(
                      provider["imageUrl"],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildFallback(),
                    )
                  : _buildFallback(),
            ),
          ),
          SizedBox(width: AppSizes.w(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _infoRow(
                  context: context,
                  icon: Image.asset(
                    AssetsManager.experience,
                    width: AppSizes.w(16),
                    height: AppSizes.w(16),
                  ),
                  value: AppLocalizations.of(
                    context,
                  ).yearValue((provider["yearsOfExperience"] as num?)?.toInt() ?? 0),
                  label: AppLocalizations.of(context).scientificExperience,
                ),
                SizedBox(height: AppSizes.h(8)),
                _infoRow(
                  context: context,
                  icon: Image.asset(
                    AssetsManager.distance,
                    width: AppSizes.w(16),
                    height: AppSizes.w(16),
                    color: colorScheme.primary,
                  ),
                  value: location.isNotEmpty ? location : '-',
                  label: AppLocalizations.of(context).area,
                ),
                SizedBox(height: AppSizes.h(8)),
                _infoRow(
                  context: context,
                  icon: Icon(
                    Icons.star_rounded,
                    size: AppSizes.w(16),
                    color: Colors.orange,
                  ),
                  value: averageRating.toStringAsFixed(1),
                  label: AppLocalizations.of(
                    context,
                  ).ratingsCount(ratingsCount),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required BuildContext context,
    required Widget icon,
    required String value,
    required String label,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            SizedBox(width: AppSizes.w(6)),
            Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSizes.h(2)),
        Padding(
          padding: EdgeInsets.only(left: AppSizes.w(22)),
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallback() {
    return Center(
      child: Text(
        (provider["name"] ?? "?").toString().isNotEmpty
            ? (provider["name"] ?? "?").toString()[0].toUpperCase()
            : '?',
        style: TextStyle(
          fontSize: AppSizes.sp(28),
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
