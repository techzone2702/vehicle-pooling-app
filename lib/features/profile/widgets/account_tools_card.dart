import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';

/// Grouped navigation shortcuts to active account and mobility screens.
class AccountToolsCard extends StatelessWidget {
  final VoidCallback? onReturnedFromVehicles;

  const AccountToolsCard({
    super.key,
    this.onReturnedFromVehicles,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              AppConstants.spaceSm,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: tokens.primarySoft,
                  child: Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: tokens.brandPrimary,
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account & Mobility Tools',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Manage vehicles, requests, alerts, and routes',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _ToolNavigationTile(
            icon: Icons.directions_car_outlined,
            title: 'My Vehicles',
            subtitle: 'Manage registered vehicles and seats',
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.vehicles);
              onReturnedFromVehicles?.call();
            },
          ),
          Divider(height: 1, indent: 56, color: tokens.divider),
          _ToolNavigationTile(
            icon: Icons.pending_actions_outlined,
            title: 'Driver Requests',
            subtitle: 'Review incoming passenger booking requests',
            onTap: () => Navigator.pushNamed(context, AppRoutes.driverRequests),
          ),
          Divider(height: 1, indent: 56, color: tokens.divider),
          _ToolNavigationTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Ride updates and booking alerts',
            onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          Divider(height: 1, indent: 56, color: tokens.divider),
          _ToolNavigationTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Ride Discussion',
            subtitle: 'Messages with drivers and passengers',
            onTap: () => Navigator.pushNamed(context, AppRoutes.chat),
          ),
          Divider(height: 1, indent: 56, color: tokens.divider),
          _ToolNavigationTile(
            icon: Icons.map_outlined,
            title: 'Route & Map',
            subtitle: 'Preview pickup routes and map view',
            onTap: () => Navigator.pushNamed(context, AppRoutes.map),
          ),
        ],
      ),
    );
  }
}

class _ToolNavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolNavigationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        child: Icon(icon, size: 20, color: tokens.brandPrimary),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: tokens.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
      onTap: onTap,
    );
  }
}
