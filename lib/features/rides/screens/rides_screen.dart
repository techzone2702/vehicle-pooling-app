import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Screen displaying offered rides and search results.
class RidesScreen extends StatelessWidget {
  const RidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(title: const Text('Available Rides')),
      body: ResponsiveContentContainer(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          Formatters.formatCurrency(150.0),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: tokens.brandPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Chip(
                          label: Text(
                            '3 seats left',
                            style: TextStyle(
                              fontSize: 12,
                              color: tokens.onPrimarySoft,
                            ),
                          ),
                          backgroundColor: tokens.primarySoft,
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Icon(
                          Icons.trip_origin,
                          size: 16,
                          color: tokens.brandPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Downtown Metro Station',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 7),
                      child: SizedBox(
                        height: 16,
                        child: VerticalDivider(
                          thickness: 1.5,
                          color: tokens.border,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: tokens.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tech Park Campus',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: tokens.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Departure: Today at 06:30 PM',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.textSecondary),
                        ),
                      ],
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
}
