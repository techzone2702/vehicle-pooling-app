import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/booking_model.dart';
import '../../../models/ride_model.dart';

/// Card displaying a passenger booking from [BookingModel], enriched with
/// driver, vehicle, and per-seat fare data from its associated [RideModel]
/// when available.
class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final RideModel? ride;
  final VoidCallback onViewDetails;
  final VoidCallback? onCancelRequest;

  const BookingCard({
    super.key,
    required this.booking,
    this.ride,
    required this.onViewDetails,
    this.onCancelRequest,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final statusBadge = bookingStatusStyle(tokens, booking.status);

    final pickup = booking.source ?? ride?.source ?? 'Pickup Point';
    final destination =
        booking.destination ?? ride?.destination ?? 'Drop-off Destination';
    final departure = booking.departureTime ?? ride?.departureTime;
    final driverName = ride?.driverName?.trim();
    final driverRating = ride?.driverRating;
    final vehicleInfo = ride?.vehicleInfo?.trim();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onViewDetails,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Booking ID + Created Timestamp + Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              booking.status == BookingStatus.accepted
                                  ? Icons.verified_rounded
                                  : Icons.bookmark_rounded,
                              size: 16,
                              color: booking.status == BookingStatus.accepted
                                  ? tokens.brandPrimary
                                  : Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Booking #${booking.id.toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: tokens.textPrimary,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Requested ${Formatters.formatDate(booking.requestedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBadge.bg,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusBadge.icon, size: 12, color: statusBadge.fg),
                        const SizedBox(width: 4),
                        Text(
                          statusBadge.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusBadge.fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Divider(height: 20),

              // Route Timeline
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      children: [
                        Icon(
                          Icons.trip_origin_rounded,
                          size: 15,
                          color: tokens.brandPrimary,
                        ),
                        Container(
                          width: 2,
                          height: 18,
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          color: tokens.border,
                        ),
                        Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: tokens.error,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pickup,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          destination,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spaceMd),

              // Trip Details Strip (Departure, Driver/Vehicle when present, Seats & Fare)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(color: tokens.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (departure != null) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: tokens.brandPrimary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              Formatters.formatDateTime(departure),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],
                    if (driverName != null && driverName.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: tokens.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              driverName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ),
                          if (driverRating != null) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Color(0xFFFFB300),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              driverRating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],
                    if (vehicleInfo != null && vehicleInfo.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.directions_car_rounded,
                            size: 14,
                            color: tokens.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              vehicleInfo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            ride != null
                                ? '${Formatters.formatSeats(booking.seatsBooked)} • ${Formatters.formatCurrency(ride!.pricePerSeat)}/seat'
                                : Formatters.formatSeats(booking.seatsBooked),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Text(
                          Formatters.formatCurrency(booking.totalPrice),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: tokens.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (booking.status == BookingStatus.accepted) ...[
                const SizedBox(height: AppConstants.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.primarySoft,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 15,
                        color: tokens.brandPrimary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Ride confirmed! Be at the pickup spot 5 mins before departure.',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.onPrimarySoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppConstants.spaceMd),

              // Actions Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final detailsBtn = OutlinedButton.icon(
                    onPressed: onViewDetails,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.info_outline_rounded, size: 16),
                    label: const Text(
                      'View Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13),
                    ),
                  );

                  final cancelBtn = onCancelRequest != null
                      ? OutlinedButton.icon(
                          onPressed: onCancelRequest,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: tokens.error,
                            side: BorderSide(color: tokens.error),
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: const Text(
                            'Cancel Request',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13),
                          ),
                        )
                      : null;

                  if (cancelBtn == null) {
                    return SizedBox(width: double.infinity, child: detailsBtn);
                  }

                  if (constraints.maxWidth >= 280) {
                    return Row(
                      children: [
                        Expanded(child: detailsBtn),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(child: cancelBtn),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      detailsBtn,
                      const SizedBox(height: AppConstants.spaceSm),
                      cancelBtn,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shared semantic status badge styling for [BookingStatus].
  static ({Color bg, Color fg, String label, IconData icon})
  bookingStatusStyle(AppColorTokens tokens, BookingStatus status) {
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
