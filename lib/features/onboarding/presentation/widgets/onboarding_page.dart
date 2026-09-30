import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/features/onboarding/presentation/widgets/onboarding_indicator.dart';
import 'package:fixgo/features/onboarding/presentation/widgets/onboarding_nav_button.dart';
import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  final int currentIndex;
  final int totalPages;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.description,
    required this.currentIndex,
    required this.totalPages,
    this.isLast = false,
    required this.onSkip,
    required this.onNext,
    this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final buttonText = currentIndex < 2
        ? AppLocalizations.of(context).continueLabel
        : AppLocalizations.of(context).startNow;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: ColorsManager.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context).skip,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.primaryColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final imageWidth = AppSizes.w(320).clamp(
                              0.0,
                              constraints.maxWidth,
                            );
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  top: 22,
                                  left: 18,
                                  right: 18,
                                  bottom: 10,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          ColorsManager.primaryColor.withValues(
                                            alpha: 0.3,
                                          ),
                                          ColorsManager.primaryColor.withValues(
                                            alpha: 0.00,
                                          ),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                ),
                                Hero(
                                  tag: 'onboarding-image-$currentIndex',
                                  child: Image.asset(
                                    image,
                                    width: imageWidth,
                                    height: constraints.maxHeight,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontSize: 20,
                          fontFamily: 'Alyamama',
                          color: ColorsManager.black,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          description,
                          textAlign: TextAlign.start,
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: 14,
                            fontFamily: 'Alyamama',
                            color: ColorsManager.darkGrey,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
                          (index) => OnboardingIndicator(
                            index: index,
                            currentIndex: currentIndex,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OnboardingNavButton(
                        text: buttonText,
                        onTap: currentIndex < 2 ? onNext : onSkip,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
