import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// A custom-composed, modern illustration representing carpooling and shared mobility.
class CarpoolingIllustration extends StatelessWidget {
  final double height;

  const CarpoolingIllustration({super.key, this.height = 240});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    final hubSurface = tokens.surfaceElevated;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ambient soft background glow
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    tokens.primarySoft.withValues(alpha: 0.85),
                    tokens.primarySoft.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                  stops: const [0.3, 0.7, 1.0],
                ),
              ),
            ),

            // Route arc backdrop
            Container(
              width: 260,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: tokens.brandPrimary.withValues(alpha: 0.22),
                  width: 2,
                ),
              ),
            ),

            // Floating Central Vehicle Hub
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: hubSurface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.border),
                boxShadow: [
                  BoxShadow(
                    color: tokens.brandPrimary.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.directions_car_filled_rounded,
                size: 56,
                color: tokens.brandPrimary,
              ),
            ),

            // Origin Pin badge (Top Left)
            Positioned(
              left: 20,
              top: 36,
              child: _buildBadge(
                context,
                icon: Icons.my_location,
                iconColor: tokens.brandPrimary,
                label: 'Pickup',
                backgroundColor: hubSurface,
              ),
            ),

            // Destination Pin badge (Bottom Right)
            Positioned(
              right: 20,
              bottom: 36,
              child: _buildBadge(
                context,
                icon: Icons.location_on_rounded,
                iconColor: tokens.error,
                label: 'Destination',
                backgroundColor: hubSurface,
              ),
            ),

            // Passengers Share Pill (Top Right)
            Positioned(
              right: 24,
              top: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tokens.secondarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  border: Border.all(
                    color: secondaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group_rounded, size: 15, color: secondaryColor),
                    const SizedBox(width: 4),
                    Text(
                      '3 Shared',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: tokens.onSecondarySoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Eco Savings Pill (Bottom Left)
            Positioned(
              left: 24,
              bottom: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tokens.primarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  border: Border.all(
                    color: tokens.brandPrimary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      size: 15,
                      color: tokens.brandPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Eco Commute',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: tokens.onPrimarySoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color backgroundColor,
  }) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: tokens.border),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
