import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/booking_model.dart';
import '../../../models/ride_model.dart';

/// Compact preview of upcoming rides backed by real [RideModel] offers and
/// accepted [BookingModel] reservations from the app's ride/booking services.
class UpcomingRidesSection extends StatelessWidget {
  final List<RideModel> offeredRides;
  final List<BookingModel> acceptedBookings;
  final VoidCallback onViewAll;
  final VoidCallback? onFindRide;

  const UpcomingRidesSection({
    super.key,
    required this.offeredRides,
    required this.acceptedBookings,
    required this.onViewAll,
    this.onFindRide,
  });

  List<_UpcomingRidePreview> _buildUpcomingItems() {
    final now = DateTime.now();
    final items = <_UpcomingRidePreview>[];

    for (final ride in offeredRides) {
      if (ride.status == RideStatus.scheduled &&
          ride.departureTime.isAfter(now)) {
        items.add(
          _UpcomingRidePreview(
            source: ride.source,
            destination: ride.destination,
            departureTime: ride.departureTime,
            subtitle:
                '${ride.availableSeats} of ${ride.totalSeats} seats available',
            price: ride.pricePerSeat,
            roleLabel: 'Offering',
            isOffering: true,
          ),
        );
      }
    }

    for (final booking in acceptedBookings) {
      if (booking.status == BookingStatus.accepted &&
          (booking.departureTime == null ||
              booking.departureTime!.isAfter(now))) {
        items.add(
          _UpcomingRidePreview(
            source: booking.source ?? 'Pickup Point',
            destination: booking.destination ?? 'Drop-off Destination',
            departureTime: booking.departureTime ?? booking.requestedAt,
            subtitle: Formatters.formatSeats(booking.seatsBooked),
            price: booking.totalPrice,
            roleLabel: 'Confirmed',
            isOffering: false,
          ),
        );
      }
    }

    items.sort((a, b) => a.departureTime.compareTo(b.departureTime));
    return items.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final upcomingItems = _buildUpcomingItems();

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
                  fontWeight: FontWeight.w700,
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
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceSm),

        if (upcomingItems.isEmpty)
          _EmptyPreviewCard(
            icon: Icons.directions_car_outlined,
            title: 'No upcoming rides yet',
            description:
                'Find a shared ride or publish your next commute to see it here.',
            actionLabel: 'Find a Ride',
            onAction:
                onFindRide ??
                () => Navigator.pushNamed(context, AppRoutes.findRide),
          )
        else
          Column(
            children: [
              for (int i = 0; i < upcomingItems.length; i++) ...[
                _UpcomingRideCard(item: upcomingItems[i], onTap: onViewAll),
                if (i < upcomingItems.length - 1)
                  const SizedBox(height: AppConstants.spaceMd),
              ],
            ],
          ),
      ],
    );
  }
}

class _UpcomingRidePreview {
  final String source;
  final String destination;
  final DateTime departureTime;
  final String subtitle;
  final double price;
  final String roleLabel;
  final bool isOffering;

  const _UpcomingRidePreview({
    required this.source,
    required this.destination,
    required this.departureTime,
    required this.subtitle,
    required this.price,
    required this.roleLabel,
    required this.isOffering,
  });
}

class _UpcomingRideCard extends StatelessWidget {
  final _UpcomingRidePreview item;
  final VoidCallback onTap;

  const _UpcomingRideCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final badgeBg = item.isOffering ? tokens.primarySoft : tokens.secondarySoft;
    final badgeFg = item.isOffering
        ? tokens.onPrimarySoft
        : tokens.onSecondarySoft;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(color: tokens.border),
          ),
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
                          Icons.schedule_rounded,
                          size: 15,
                          color: tokens.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            Formatters.formatDateTime(item.departureTime),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                    ),
                    child: Text(
                      item.roleLabel,
                      style: TextStyle(
                        color: badgeFg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
                    size: 14,
                    color: tokens.brandPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.source,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                  Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: tokens.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.destination,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.formatCurrency(item.price),
                    style: TextStyle(
                      color: tokens.brandPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPreviewCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyPreviewCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: tokens.primarySoft,
            child: Icon(icon, color: tokens.brandPrimary, size: 24),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: tokens.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
