import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/booking_model.dart';

/// Compact preview of recent passenger bookings and pending driver join requests,
/// backed directly by [PlaceholderBookingService].
class RecentActivitySection extends StatelessWidget {
  final List<BookingModel> recentBookings;
  final int pendingDriverRequestCount;
  final VoidCallback onViewBookings;
  final VoidCallback? onReviewRequests;
  final VoidCallback? onFindRide;

  const RecentActivitySection({
    super.key,
    required this.recentBookings,
    this.pendingDriverRequestCount = 0,
    required this.onViewBookings,
    this.onReviewRequests,
    this.onFindRide,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final sortedBookings = List<BookingModel>.from(recentBookings)
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    final previewItems = sortedBookings.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pendingDriverRequestCount > 0) ...[
          _DriverRequestBanner(
            count: pendingDriverRequestCount,
            onTap:
                onReviewRequests ??
                () => Navigator.pushNamed(context, AppRoutes.driverRequests),
          ),
          const SizedBox(height: AppConstants.largePadding),
        ],

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Recent Bookings',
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
              onPressed: onViewBookings,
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

        if (previewItems.isEmpty)
          Container(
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
                  radius: 22,
                  backgroundColor: tokens.surfaceSubtle,
                  child: Icon(
                    Icons.confirmation_number_outlined,
                    color: tokens.textSecondary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  'No recent bookings',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Requests you send to join rides will appear here.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                TextButton(
                  onPressed:
                      onFindRide ??
                      () => Navigator.pushNamed(context, AppRoutes.findRide),
                  child: const Text('Browse Rides'),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              children: [
                for (int i = 0; i < previewItems.length; i++)
                  _BookingPreviewTile(
                    booking: previewItems[i],
                    showDivider: i < previewItems.length - 1,
                    onTap: onViewBookings,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DriverRequestBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _DriverRequestBanner({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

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
            border: Border.all(color: tokens.warning.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: tokens.warningSoft,
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: tokens.onWarningSoft,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count pending ride ${count == 1 ? 'request' : 'requests'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Review passenger requests for your offered rides',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: tokens.warningSoft,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  'Review',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.onWarningSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingPreviewTile extends StatelessWidget {
  final BookingModel booking;
  final bool showDivider;
  final VoidCallback onTap;

  const _BookingPreviewTile({
    required this.booking,
    required this.showDivider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final badge = _statusStyle(tokens, booking.status);
    final routeTitle =
        '${booking.source ?? "Pickup"} → ${booking.destination ?? "Destination"}';

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: badge.bg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(badge.icon, color: badge.fg, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routeTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${Formatters.formatSeats(booking.seatsBooked)} • ${Formatters.formatCurrency(booking.totalPrice)} • ${Formatters.formatRelativeTime(booking.requestedAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badge.bg,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Text(
                    badge.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badge.fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, indent: 52, endIndent: 14),
      ],
    );
  }

  ({Color bg, Color fg, String label, IconData icon}) _statusStyle(
    AppColorTokens tokens,
    BookingStatus status,
  ) {
    switch (status) {
      case BookingStatus.pending:
        return (
          bg: tokens.warningSoft,
          fg: tokens.onWarningSoft,
          label: 'Pending',
          icon: Icons.hourglass_top_rounded,
        );
      case BookingStatus.accepted:
        return (
          bg: tokens.primarySoft,
          fg: tokens.onPrimarySoft,
          label: 'Accepted',
          icon: Icons.check_circle_rounded,
        );
      case BookingStatus.rejected:
        return (
          bg: tokens.errorSoft,
          fg: tokens.onErrorSoft,
          label: 'Rejected',
          icon: Icons.cancel_rounded,
        );
      case BookingStatus.cancelled:
        return (
          bg: tokens.surfaceSubtle,
          fg: tokens.textSecondary,
          label: 'Cancelled',
          icon: Icons.block_rounded,
        );
    }
  }
}
