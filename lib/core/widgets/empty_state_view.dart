import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_theme_extensions.dart';
import 'custom_button.dart';

/// Reusable empty state view displaying an icon, title, description,
/// and optional action button using centralized theme tokens.
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionText;
  final VoidCallback? onActionPressed;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionText,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: tokens.primarySoft,
              child: Icon(icon, size: 38, color: tokens.brandPrimary),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
            ),
            if (actionText != null && onActionPressed != null) ...[
              const SizedBox(height: AppConstants.largePadding),
              CustomButton(
                text: actionText!,
                onPressed: onActionPressed,
                width: 220,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
