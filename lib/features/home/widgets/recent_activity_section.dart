import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// Recent Activity feed on the dashboard displaying recent trip events and confirmations.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(color: tokens.border),
            boxShadow: [
              BoxShadow(
                color: tokens.shadow,
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildActivityTile(
                context,
                icon: Icons.check_circle_rounded,
                iconColor: tokens.brandPrimary,
                bgColor: tokens.primarySoft,
                title: 'Ride request accepted',
                description:
                    'Driver Amit accepted your seat request for Koramangala',
                time: '15m ago',
                showDivider: true,
              ),
              _buildActivityTile(
                context,
                icon: Icons.directions_car_rounded,
                iconColor: Theme.of(context).colorScheme.secondary,
                bgColor: tokens.secondarySoft,
                title: 'New ride available',
                description:
                    '3 drivers traveling to Whitefield tomorrow morning',
                time: '1h ago',
                showDivider: true,
              ),
              _buildActivityTile(
                context,
                icon: Icons.confirmation_number_rounded,
                iconColor: tokens.warning,
                bgColor: tokens.warningSoft,
                title: 'Booking confirmation',
                description: 'Your trip to Electronic City has been confirmed',
                time: '3h ago',
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String description,
    required String time,
    required bool showDivider,
  }) {
    final tokens = context.appColors;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 10,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: tokens.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, indent: 50, endIndent: 14),
      ],
    );
  }
}
