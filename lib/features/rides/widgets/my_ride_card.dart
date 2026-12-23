import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/booking_model.dart';
import '../../../models/ride_model.dart';

/// Card displaying an offered ride from [RideModel] alongside real passenger
/// request counts from [BookingModel], a route timeline, and working actions.
class MyRideCard extends StatelessWidget {
  final RideModel ride;
  final List<BookingModel> rideRequests;
  final VoidCallback onViewDetails;
  final VoidCallback onViewRequests;

  const MyRideCard({
    super.key,
    required this.ride,
    required this.rideRequests,
    required this.onViewDetails,
    required this.onViewRequests,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final statusStyle = _statusBadgeStyle(tokens, ride.status);
    final pendingCount = rideRequests
        .where((b) => b.status == BookingStatus.pending)
        .length;
    final acceptedSeats = rideRequests
        .where((b) => b.status == BookingStatus.accepted)
        .fold<int>(0, (sum, b) => sum + b.seatsBooked);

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
              // Header: Departure Date/Time + Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 15,
                          color: tokens.brandPrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            Formatters.formatDateTime(ride.departureTime),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: tokens.textPrimary,
                                ),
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
                      color: statusStyle.bg,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                    ),
                    child: Text(
                      statusStyle.label,
                      style: TextStyle(
                        color: statusStyle.fg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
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
                          ride.source,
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
                          ride.destination,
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

              // Metadata Strip: Vehicle, Seats, Price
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
                    if (ride.vehicleInfo != null &&
                        ride.vehicleInfo!.trim().isNotEmpty) ...[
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
                              ride.vehicleInfo!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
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
                          child: Row(
                            children: [
                              Icon(
                                Icons.airline_seat_recline_normal_rounded,
                                size: 14,
                                color: tokens.brandPrimary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  '${ride.availableSeats} of ${ride.totalSeats} seats left',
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
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Text(
                          '${Formatters.formatCurrency(ride.pricePerSeat)} / seat',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: tokens.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.spaceMd),

              // Passenger Booking Summary
              Row(
                children: [
                  Icon(
                    Icons.group_outlined,
                    size: 15,
                    color: pendingCount > 0
                        ? tokens.warning
                        : tokens.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _bookingSummaryText(pendingCount, acceptedSeats),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: pendingCount > 0
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: pendingCount > 0
                            ? tokens.onWarningSoft
                            : tokens.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spaceMd),

              // Working Management Actions
              LayoutBuilder(
                builder: (context, constraints) {
                  final detailsButton = OutlinedButton.icon(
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

                  final requestsLabel = pendingCount > 0
                      ? 'Requests ($pendingCount)'
                      : 'Requests';
                  final requestsButton = ElevatedButton.icon(
                    onPressed: onViewRequests,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.people_outline_rounded, size: 16),
                    label: Text(
                      requestsLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  );

                  if (constraints.maxWidth >= 260) {
                    return Row(
                      children: [
                        Expanded(child: detailsButton),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(child: requestsButton),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      detailsButton,
                      const SizedBox(height: AppConstants.spaceSm),
                      requestsButton,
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

  String _bookingSummaryText(int pendingCount, int acceptedSeats) {
    if (pendingCount == 0 && acceptedSeats == 0) {
      return 'No passenger requests yet';
    }
    final parts = <String>[];
    if (pendingCount > 0) {
      parts.add('$pendingCount pending');
    }
    if (acceptedSeats > 0) {
      parts.add(
        '$acceptedSeats ${acceptedSeats == 1 ? 'seat' : 'seats'} confirmed',
      );
    }
    return parts.join(' • ');
  }

  ({Color bg, Color fg, String label}) _statusBadgeStyle(
    AppColorTokens tokens,
    RideStatus status,
  ) {
    switch (status) {
      case RideStatus.scheduled:
        return (
          bg: tokens.infoSoft,
          fg: tokens.onInfoSoft,
          label: 'Scheduled',
        );
      case RideStatus.ongoing:
        return (
          bg: tokens.warningSoft,
          fg: tokens.onWarningSoft,
          label: 'Ongoing',
        );
      case RideStatus.completed:
        return (
          bg: tokens.successSoft,
          fg: tokens.onSuccessSoft,
          label: 'Completed',
        );
      case RideStatus.cancelled:
        return (
          bg: tokens.errorSoft,
          fg: tokens.onErrorSoft,
          label: 'Cancelled',
        );
    }
  }
}
