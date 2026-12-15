import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Screen for managing registered vehicles.
class VehicleScreen extends StatelessWidget {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(title: const Text('My Vehicles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add vehicle flow ready to implement'),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
      ),
      body: ResponsiveContentContainer(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: tokens.primarySoft,
                  child: Icon(Icons.directions_car, color: tokens.brandPrimary),
                ),
                title: const Text('Honda City (2022)'),
                subtitle: const Text('License: KA-01-AB-1234 • 4 Seats'),
                trailing: Chip(
                  label: Text(
                    'Verified',
                    style: TextStyle(fontSize: 12, color: tokens.onPrimarySoft),
                  ),
                  backgroundColor: tokens.primarySoft,
                  side: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
