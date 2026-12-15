import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';

/// Prominent primary mobility actions on the Home Screen:
/// "Find a Ride" (primary passenger CTA) and "Offer a Ride" (distinct driver CTA).
class MainActionCards extends StatelessWidget {
  final VoidCallback? onFindRide;
  final VoidCallback? onOfferRide;

  const MainActionCards({super.key, this.onFindRide, this.onOfferRide});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;

        final findRideCard = _ActionCard(
          title: 'Find a Ride',
          description:
              'Search available carpools heading your way and request a seat.',
          ctaLabel: 'Find a Ride',
          badgeText: 'Passenger',
          icon: Icons.explore_rounded,
          isPrimaryEmphasis: true,
          cardBackground: isDark
              ? tokens.primarySoft.withValues(alpha: 0.45)
              : tokens.primarySoft.withValues(alpha: 0.55),
          borderColor: tokens.brandPrimary.withValues(alpha: 0.45),
          iconBg: tokens.brandPrimaryDark,
          iconColor: Colors.white,
          badgeBg: surfaceColor,
          badgeColor: tokens.onPrimarySoft,
          onTap:
              onFindRide ??
              () => Navigator.pushNamed(context, AppRoutes.findRide),
        );

        final offerRideCard = _ActionCard(
          title: 'Offer a Ride',
          description:
              'Have empty seats? Publish your route and share commute costs.',
          ctaLabel: 'Offer a Ride',
          badgeText: 'Driver',
          icon: Icons.directions_car_rounded,
          isPrimaryEmphasis: false,
          cardBackground: surfaceColor,
          borderColor: tokens.border,
          iconBg: tokens.primarySoft,
          iconColor: tokens.brandPrimary,
          badgeBg: tokens.surfaceSubtle,
          badgeColor: tokens.textSecondary,
          onTap:
              onOfferRide ??
              () => Navigator.pushNamed(context, AppRoutes.offerRide),
        );

        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: findRideCard),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(child: offerRideCard),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            findRideCard,
            const SizedBox(height: AppConstants.spaceMd),
            offerRideCard,
          ],
        );
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String description;
  final String ctaLabel;
  final String badgeText;
  final IconData icon;
  final bool isPrimaryEmphasis;
  final Color cardBackground;
  final Color borderColor;
  final Color iconBg;
  final Color iconColor;
  final Color badgeBg;
  final Color badgeColor;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.badgeText,
    required this.icon,
    required this.isPrimaryEmphasis,
    required this.cardBackground,
    required this.borderColor,
    required this.iconBg,
    required this.iconColor,
    required this.badgeBg,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Material(
      color: cardBackground,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(
              color: borderColor,
              width: isPrimaryEmphasis ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadius,
                      ),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(
                        badgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: isPrimaryEmphasis
                    ? ElevatedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: Text(ctaLabel),
                      )
                    : OutlinedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(ctaLabel),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
