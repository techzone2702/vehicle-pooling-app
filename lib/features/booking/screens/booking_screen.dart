import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/booking_model.dart';
import '../../../models/ride_model.dart';
import '../../rides/services/ride_service.dart';
import '../services/booking_service.dart';
import '../widgets/booking_card.dart';

/// Screen displaying passenger ride bookings with status filters, enriched ride
/// & driver details, a Booking Details modal, pending-request cancellation, and
/// dedicated loading, empty, and error states.
class BookingScreen extends StatefulWidget {
  final bool isTab;
  final BookingService? bookingService;
  final RideService? rideService;

  const BookingScreen({
    super.key,
    this.isTab = false,
    this.bookingService,
    this.rideService,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const String _currentUserId = 'u_1';

  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  BookingStatus? _selectedFilter; // null represents "All"
  List<BookingModel> _userBookings = [];
  Map<String, RideModel> _ridesById = {};

  BookingService get _bookingService =>
      widget.bookingService ?? PlaceholderBookingService.instance;
  RideService get _rideService =>
      widget.rideService ?? PlaceholderRideService.instance;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      final rawBookings = await _bookingService.getBookingsForUser(
        _currentUserId,
      );
      final bookings = List<BookingModel>.from(rawBookings)
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

      final rideIds = bookings.map((b) => b.rideId).toSet().toList();
      final fetchedRides = await Future.wait(
        rideIds.map((id) async {
          try {
            return await _rideService.getRideById(id);
          } catch (_) {
            return null;
          }
        }),
      );

      final rideMap = <String, RideModel>{};
      for (final ride in fetchedRides) {
        if (ride != null) {
          rideMap[ride.id] = ride;
        }
      }

      if (!mounted) return;
      setState(() {
        _userBookings = bookings;
        _ridesById = rideMap;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage =
            'Unable to load your bookings right now. Please try again.';
      });
    }
  }

  Future<void> _openFindRide() async {
    await Navigator.pushNamed(context, AppRoutes.findRide);
    if (mounted) {
      await _loadBookings();
    }
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    if (booking.status != BookingStatus.pending) return;

    final tokens = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Join Request'),
        content: const Text(
          'Are you sure you want to cancel this join request? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Request'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: tokens.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _bookingService.updateBookingStatus(
          bookingId: booking.id,
          status: BookingStatus.cancelled,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Join request cancelled successfully.'),
            ),
          );
          await _loadBookings();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: tokens.error,
            ),
          );
        }
      }
    }
  }

  List<BookingModel> get _filteredBookings {
    if (_selectedFilter == null) return _userBookings;
    return _userBookings.where((b) => b.status == _selectedFilter).toList();
  }

  int _countForStatus(BookingStatus? status) {
    if (status == null) return _userBookings.length;
    return _userBookings.where((b) => b.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        automaticallyImplyLeading: !widget.isTab,
        actions: [
          IconButton(
            key: const ValueKey('appbar_find_ride_btn'),
            onPressed: _openFindRide,
            icon: Icon(Icons.explore_outlined, color: tokens.brandPrimary),
            tooltip: 'Find a Ride',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Sub-header consistent with Home & My Rides
            Container(
              color: Theme.of(context).colorScheme.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResponsiveContentContainer(
                    maxWidth: AppConstants.maxWideContentWidth,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        ResponsiveLayout.horizontalPadding(context),
                        AppConstants.spaceSm,
                        ResponsiveLayout.horizontalPadding(context),
                        AppConstants.spaceSm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Track and manage your ride bookings',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: tokens.textSecondary),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceSm),
                          TextButton.icon(
                            key: const ValueKey('header_find_ride_btn'),
                            onPressed: _openFindRide,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.search_rounded, size: 16),
                            label: const Text('Find a Ride'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: tokens.divider),
                ],
              ),
            ),

            // Body Content
            Expanded(
              child: _isLoading
                  ? const LoadingIndicator(message: 'Loading your bookings...')
                  : _hasError
                  ? _buildErrorState()
                  : _buildMainContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    final tokens = context.appColors;

    return ResponsiveContentContainer(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(color: tokens.error.withValues(alpha: 0.35)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: tokens.errorSoft,
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 32,
                    color: tokens.error,
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  'Unable to Load Bookings',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.smallPadding),
                Text(
                  _errorMessage ??
                      'Something went wrong while fetching your bookings.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
                ),
                const SizedBox(height: AppConstants.largePadding),
                CustomButton(
                  text: 'Retry',
                  icon: Icons.refresh_rounded,
                  width: 180,
                  onPressed: _loadBookings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);
    final maxWidth = ResponsiveLayout.isExpanded(context)
        ? AppConstants.maxWideContentWidth
        : AppConstants.maxContentWidth;
    final filtered = _filteredBookings;

    return ResponsiveContentContainer(
      maxWidth: maxWidth,
      child: RefreshIndicator(
        onRefresh: _loadBookings,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPad,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Filter Chips
              _buildFilterBar(),
              const SizedBox(height: AppConstants.defaultPadding),

              if (_userBookings.isEmpty)
                EmptyStateView(
                  icon: Icons.bookmark_border_rounded,
                  title: 'No Bookings Yet',
                  description:
                      'You haven\'t requested to join any rides yet. Search for available rides and send requests to carpoolers.',
                  actionText: 'Find a Ride',
                  onActionPressed: _openFindRide,
                )
              else if (filtered.isEmpty)
                _buildFilteredEmptyState()
              else
                _buildResponsiveBookingGrid(filtered),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    final filters = <(BookingStatus?, String)>[
      (null, 'All'),
      (BookingStatus.pending, 'Pending'),
      (BookingStatus.accepted, 'Accepted'),
      (BookingStatus.rejected, 'Rejected'),
      (BookingStatus.cancelled, 'Cancelled'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < filters.length; i++) ...[
            _buildFilterChip(
              status: filters[i].$1,
              label: filters[i].$2,
              count: _countForStatus(filters[i].$1),
            ),
            if (i < filters.length - 1)
              const SizedBox(width: AppConstants.spaceSm),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required BookingStatus? status,
    required String label,
    required int count,
  }) {
    final tokens = context.appColors;
    final selected = _selectedFilter == status;
    final style = status != null
        ? BookingCard.bookingStatusStyle(tokens, status)
        : (
            bg: tokens.primarySoft,
            fg: tokens.onPrimarySoft,
            label: 'All',
            icon: Icons.list_rounded,
          );

    final selectedBg = status == null ? tokens.primarySoft : style.bg;
    final selectedFg = status == null ? tokens.onPrimarySoft : style.fg;
    final selectedBorder = status == null
        ? tokens.brandPrimary
        : (status == BookingStatus.cancelled ? tokens.border : style.fg);

    return ChoiceChip(
      key: ValueKey('booking_filter_${status?.name ?? 'all'}'),
      label: Text('$label ($count)'),
      selected: selected,
      showCheckmark: false,
      selectedColor: selectedBg,
      backgroundColor: Theme.of(context).colorScheme.surface,
      side: BorderSide(color: selected ? selectedBorder : tokens.border),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? selectedFg : tokens.textSecondary,
      ),
      onSelected: (_) {
        if (_selectedFilter == status) return;
        setState(() {
          _selectedFilter = status;
        });
      },
    );
  }

  Widget _buildFilteredEmptyState() {
    final tokens = context.appColors;
    final statusLabel = _statusLabel(_selectedFilter);

    return Container(
      padding: const EdgeInsets.all(AppConstants.largePadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: tokens.primarySoft,
            child: Icon(
              Icons.filter_list_off_rounded,
              size: 28,
              color: tokens.brandPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'No $statusLabel Bookings',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            'You currently have no bookings with ${statusLabel.toLowerCase()} status.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppConstants.spaceSm,
            runSpacing: AppConstants.spaceSm,
            children: [
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedFilter = null;
                  });
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('Show All Bookings'),
              ),
              ElevatedButton.icon(
                onPressed: _openFindRide,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Find a Ride'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveBookingGrid(List<BookingModel> bookings) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 700;

        if (!useTwoColumns) {
          return Column(
            children: [
              for (int i = 0; i < bookings.length; i++) ...[
                _buildBookingItem(bookings[i]),
                if (i < bookings.length - 1)
                  const SizedBox(height: AppConstants.defaultPadding),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < bookings.length; i += 2) {
          final first = bookings[i];
          final second = i + 1 < bookings.length ? bookings[i + 1] : null;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildBookingItem(first)),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: second != null
                      ? _buildBookingItem(second)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          if (i + 2 < bookings.length) {
            rows.add(const SizedBox(height: AppConstants.defaultPadding));
          }
        }
        return Column(children: rows);
      },
    );
  }

  Widget _buildBookingItem(BookingModel booking) {
    final ride = _ridesById[booking.rideId];
    return BookingCard(
      booking: booking,
      ride: ride,
      onViewDetails: () => _showBookingDetails(booking, ride),
      onCancelRequest: booking.status == BookingStatus.pending
          ? () => _cancelBooking(booking)
          : null,
    );
  }

  void _showBookingDetails(BookingModel booking, RideModel? ride) {
    final pickup = booking.source ?? ride?.source ?? 'Pickup Point';
    final destination =
        booking.destination ?? ride?.destination ?? 'Drop-off Destination';
    final departure = booking.departureTime ?? ride?.departureTime;
    final driverName = ride?.driverName?.trim();
    final driverRating = ride?.driverRating;
    final vehicleInfo = ride?.vehicleInfo?.trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final tokens = sheetContext.appColors;
        final statusStyle = BookingCard.bookingStatusStyle(
          tokens,
          booking.status,
        );

        return Container(
          decoration: BoxDecoration(
            color: tokens.surfaceElevated,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppConstants.radiusXl),
            ),
          ),
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Booking Details',
                              style: Theme.of(sheetContext).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: tokens.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Booking #${booking.id.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusStyle.bg,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusPill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              statusStyle.icon,
                              size: 13,
                              color: statusStyle.fg,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              statusStyle.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusStyle.fg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Complete Route Card
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    decoration: BoxDecoration(
                      color: tokens.surfaceSubtle,
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadius,
                      ),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.trip_origin_rounded,
                              size: 16,
                              color: tokens.brandPrimary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pickup Point',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    pickup,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: tokens.error,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Drop-off Destination',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    destination,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppConstants.spaceMd),

                  // Departure Date & Time
                  if (departure != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _buildDetailTile(
                            sheetContext,
                            icon: Icons.calendar_today_rounded,
                            label: 'Departure Date',
                            value: Formatters.formatDate(departure),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: _buildDetailTile(
                            sheetContext,
                            icon: Icons.access_time_rounded,
                            label: 'Departure Time',
                            value: Formatters.formatTime(departure),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                  ],

                  // Seat & Fare Breakdown
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailTile(
                          sheetContext,
                          icon: Icons.airline_seat_recline_normal_rounded,
                          label: 'Seats Booked',
                          value: Formatters.formatSeats(booking.seatsBooked),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: _buildDetailTile(
                          sheetContext,
                          icon: Icons.payments_outlined,
                          label: 'Total Fare',
                          value: ride != null
                              ? '${Formatters.formatCurrency(booking.totalPrice)} (${Formatters.formatCurrency(ride.pricePerSeat)}/seat)'
                              : Formatters.formatCurrency(booking.totalPrice),
                        ),
                      ),
                    ],
                  ),

                  // Driver & Vehicle info when available from RideModel
                  if (driverName != null && driverName.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    _buildDetailTile(
                      sheetContext,
                      icon: Icons.person_outline_rounded,
                      label: 'Driver Details',
                      value: driverRating != null
                          ? '$driverName • ★ ${driverRating.toStringAsFixed(1)}'
                          : driverName,
                    ),
                  ],
                  if (vehicleInfo != null && vehicleInfo.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    _buildDetailTile(
                      sheetContext,
                      icon: Icons.directions_car_rounded,
                      label: 'Vehicle Specifications',
                      value: vehicleInfo,
                    ),
                  ],
                  if (ride?.notes != null &&
                      ride!.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    _buildDetailTile(
                      sheetContext,
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Driver Instructions',
                      value: ride.notes!.trim(),
                    ),
                  ],

                  const SizedBox(height: AppConstants.spaceSm),
                  _buildDetailTile(
                    sheetContext,
                    icon: Icons.history_rounded,
                    label: 'Booking Timeline',
                    value: booking.respondedAt != null
                        ? 'Requested ${Formatters.formatDateTime(booking.requestedAt)}\nUpdated ${Formatters.formatDateTime(booking.respondedAt!)}'
                        : 'Requested ${Formatters.formatDateTime(booking.requestedAt)}',
                  ),

                  const SizedBox(height: AppConstants.defaultPadding),

                  if (booking.status == BookingStatus.pending) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _cancelBooking(booking);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tokens.error,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Cancel Request'),
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                  ],

                  CustomButton(
                    text: 'Close',
                    isOutlined: true,
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: tokens.brandPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(BookingStatus? status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.accepted:
        return 'Accepted';
      case BookingStatus.rejected:
        return 'Rejected';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case null:
        return 'All';
    }
  }
}
