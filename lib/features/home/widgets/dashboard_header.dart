import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';

/// Personalized Home welcome header with time-aware greeting, prompt subtitle,
/// notification shortcut, and profile avatar shortcut.
class DashboardHeader extends StatelessWidget {
  final String userName;
  final String subtitle;
  final bool hasUnreadNotifications;
  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationsTap;

  const DashboardHeader({
    super.key,
    this.userName = 'Rahul Sharma',
    this.subtitle = 'Where would you like to go?',
    this.hasUnreadNotifications = false,
    this.onProfileTap,
    this.onNotificationsTap,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Greeting, User Name, and Mobility Prompt
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: tokens.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.spaceMd),

        // Notification & Profile Shortcuts
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.border),
              ),
              child: Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 22),
                    color: tokens.textPrimary,
                    tooltip: 'Notifications',
                    onPressed:
                        onNotificationsTap ??
                        () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                  ),
                  if (hasUnreadNotifications)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: tokens.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppConstants.spaceSm),
            Semantics(
              button: true,
              label: 'Open profile',
              child: InkWell(
                onTap:
                    onProfileTap ??
                    () => Navigator.pushNamed(context, AppRoutes.profile),
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.brandPrimary, width: 1.8),
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: tokens.primarySoft,
                    child: Text(
                      _initialsFor(userName),
                      style: TextStyle(
                        color: tokens.onPrimarySoft,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
