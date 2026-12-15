import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Screen displaying notification alerts for ride updates and joining requests.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ResponsiveContentContainer(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            Card(
              margin: const EdgeInsets.only(bottom: AppConstants.smallPadding),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: tokens.primarySoft,
                  child: Icon(Icons.person_add, color: tokens.brandPrimary),
                ),
                title: const Text('New Ride Request'),
                subtitle: const Text(
                  'User B requested 1 seat for ride to Tech Park',
                ),
                trailing: Text(
                  '5m ago',
                  style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.only(bottom: AppConstants.smallPadding),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: tokens.secondarySoft,
                  child: Icon(
                    Icons.check_circle_outline,
                    color: secondaryColor,
                  ),
                ),
                title: const Text('Booking Confirmed'),
                subtitle: const Text('Driver accepted your ride request'),
                trailing: Text(
                  '1h ago',
                  style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
