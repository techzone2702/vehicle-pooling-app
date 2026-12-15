import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// Header widget displaying branding icon, title, and subtitle on authentication screens.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Column(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: tokens.primarySoft,
          child: Icon(
            Icons.directions_car_rounded,
            size: 40,
            color: tokens.brandPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding / 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }
}
