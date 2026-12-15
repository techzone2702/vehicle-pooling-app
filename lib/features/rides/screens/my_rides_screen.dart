import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Screen displaying the user's offered and joined rides.
class MyRidesScreen extends StatelessWidget {
  final bool isTab;

  const MyRidesScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    final content = DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              labelColor: tokens.brandPrimary,
              unselectedLabelColor: tokens.textSecondary,
              indicatorColor: tokens.brandPrimary,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Offered Rides'),
                Tab(text: 'Joined Rides'),
              ],
            ),
          ),
          Expanded(
            child: ResponsiveContentContainer(
              child: TabBarView(
                children: [
                  _buildOfferedRidesList(context, tokens, secondaryColor),
                  _buildJoinedRidesList(context, tokens),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rides'),
        automaticallyImplyLeading: !isTab,
      ),
      body: content,
    );
  }

  Widget _buildOfferedRidesList(
    BuildContext context,
    AppColorTokens tokens,
    Color secondaryColor,
  ) {
    final surfaceColor = Theme.of(context).colorScheme.surface;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        // Driver Requests Action Banner
        InkWell(
          onTap: () => Navigator.pushNamed(context, AppRoutes.driverRequests),
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tokens.primarySoft, surfaceColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(
                color: tokens.brandPrimary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Incoming Ride Requests',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Review & respond to passenger requests',
                        style: TextStyle(
                          fontSize: 12,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.warningSoft,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Text(
                    'Review',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: tokens.onWarningSoft,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        _buildRideSummaryCard(
          context,
          from: 'Koramangala, Bengaluru',
          to: 'Electronic City Phase 1',
          time: 'Today, 05:30 PM',
          seatsText: '3 seats left of 4',
          price: 120.0,
          status: 'Active',
          statusColor: tokens.onPrimarySoft,
          statusBg: tokens.primarySoft,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        _buildRideSummaryCard(
          context,
          from: 'Indiranagar 100ft Road',
          to: 'Whitefield Tech Park',
          time: 'Tomorrow, 08:45 AM',
          seatsText: '2 seats left of 3',
          price: 150.0,
          status: 'Scheduled',
          statusColor: secondaryColor,
          statusBg: tokens.secondarySoft,
        ),
      ],
    );
  }

  Widget _buildJoinedRidesList(BuildContext context, AppColorTokens tokens) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        _buildRideSummaryCard(
          context,
          from: 'HSR Layout Sector 2',
          to: 'Embassy Manyata Tech Park',
          time: '14 Nov, 09:00 AM',
          seatsText: '1 seat booked',
          price: 180.0,
          status: 'Confirmed',
          statusColor: tokens.onSuccessSoft,
          statusBg: tokens.successSoft,
        ),
      ],
    );
  }

  Widget _buildRideSummaryCard(
    BuildContext context, {
    required String from,
    required String to,
    required String time,
    required String seatsText,
    required double price,
    required String status,
    required Color statusColor,
    required Color statusBg,
  }) {
    final tokens = context.appColors;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.smallPadding),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: tokens.textSecondary,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Icon(
                  Icons.trip_origin_rounded,
                  size: 16,
                  color: tokens.brandPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    from,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                height: 14,
                child: VerticalDivider(thickness: 1.5, color: tokens.border),
              ),
            ),
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 16, color: tokens.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    to,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    seatsText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Formatters.formatCurrency(price),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.brandPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
