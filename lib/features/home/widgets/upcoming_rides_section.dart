import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_view.dart';

/// Section displaying upcoming scheduled rides with route, timing, seat capacity, and pricing.
class UpcomingRidesSection extends StatelessWidget {
  final VoidCallback onViewAll;
  final bool hasRides;

  const UpcomingRidesSection({
    super.key,
    required this.onViewAll,
    this.hasRides = true,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Upcoming Rides',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: tokens.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                foregroundColor: tokens.brandPrimary,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.smallPadding),

        if (!hasRides)
          const EmptyStateView(
            icon: Icons.directions_car_outlined,
            title: 'No Upcoming Rides',
            description: 'You have no rides scheduled for today or tomorrow.',
          )
        else ...[
          // Sample Ride 1
          _buildRideCard(
            context,
            source: 'Koramangala 4th Block',
            destination: 'Electronic City Phase 1',
            date: 'Today, 12 Nov',
            time: '05:30 PM',
            driverName: 'Amit Patel',
            driverRating: 4.9,
            vehicleName: 'Honda City',
            availableSeats: 3,
            price: 120.0,
            status: 'Confirmed',
            statusColor: tokens.brandPrimary,
          ),
          const SizedBox(height: AppConstants.defaultPadding),

          // Sample Ride 2
          _buildRideCard(
            context,
            source: 'Indiranagar 100ft Road',
            destination: 'Whitefield Tech Park',
            date: 'Tomorrow, 13 Nov',
            time: '08:45 AM',
            driverName: 'Priya Nair',
            driverRating: 4.8,
            vehicleName: 'Hyundai i20',
            availableSeats: 2,
            price: 150.0,
            status: 'Scheduled',
            statusColor: secondaryColor,
          ),
        ],
      ],
    );
  }

  Widget _buildRideCard(
    BuildContext context, {
    required String source,
    required String destination,
    required String date,
    required String time,
    required String driverName,
    required double driverRating,
    required String vehicleName,
    required int availableSeats,
    required double price,
    required String status,
    required Color statusColor,
  }) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Date & Time + Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: tokens.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '$date • $time',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),

          // Route Points
          Row(
            children: [
              Icon(
                Icons.trip_origin_rounded,
                size: 14,
                color: tokens.brandPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  source,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: SizedBox(
              height: 12,
              child: VerticalDivider(thickness: 1.5, color: tokens.border),
            ),
          ),
          Row(
            children: [
              Icon(Icons.location_on_rounded, size: 14, color: tokens.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  destination,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Driver info, Seats, and Price
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: tokens.primarySoft,
                child: Text(
                  driverName.substring(0, 1),
                  style: TextStyle(
                    color: tokens.brandPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driverName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      '$vehicleName • ★ $driverRating',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.formatCurrency(price),
                    style: TextStyle(
                      color: tokens.brandPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$availableSeats seats left',
                    style: TextStyle(fontSize: 10, color: tokens.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
