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
import '../../booking/services/booking_service.dart';
import '../services/ride_service.dart';
import '../widgets/my_ride_card.dart';

/// Screen displaying the user's offered rides (with status filters, live passenger
/// request counts, details modal, and Offer Ride shortcut) and joined rides.
class MyRidesScreen extends StatefulWidget {
  final bool isTab;
  final RideService? rideService;
  final BookingService? bookingService;

  const MyRidesScreen({
    super.key,
    this.isTab = false,
    this.rideService,
    this.bookingService,
  });

  @override
  State<MyRidesScreen> createState() => _MyRidesScreenState();
}

class _MyRidesScreenState extends State<MyRidesScreen>
    with SingleTickerProviderStateMixin {
  static const String _currentUserId = 'u_1';

  late final TabController _tabController;

  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  RideStatus? _selectedFilter; // null represents "All"
  List<RideModel> _offeredRides = [];
  List<BookingModel> _incomingRequests = [];
  List<BookingModel> _joinedBookings = [];

  RideService get _rideService =>
      widget.rideService ?? PlaceholderRideService.instance;
  BookingService get _bookingService =>
      widget.bookingService ?? PlaceholderBookingService.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _rideService.getRidesOfferedByDriver(_currentUserId),
        _bookingService.getIncomingRequestsForDriver(_currentUserId),
        _bookingService.getBookingsForUser(_currentUserId),
      ]);

      if (!mounted) return;

      final offered = List<RideModel>.from(results[0] as List<RideModel>)
        ..sort((a, b) => a.departureTime.compareTo(b.departureTime));
      final incoming = List<BookingModel>.from(results[1] as List<BookingModel>);
      final joined = List<BookingModel>.from(results[2] as List<BookingModel>)
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

      setState(() {
        _offeredRides = offered;
        _incomingRequests = incoming;
        _joinedBookings = joined;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Unable to load your rides right now. Please retry.';
      });
    }
  }

  Future<void> _openOfferRide() async {
    await Navigator.pushNamed(context, AppRoutes.offerRide);
    if (mounted) {
      await _loadData();
    }
  }

  Future<void> _openFindRide() async {
    await Navigator.pushNamed(context, AppRoutes.findRide);
    if (mounted) {
      await _loadData();
    }
  }

  Future<void> _openDriverRequests() async {
    await Navigator.pushNamed(context, AppRoutes.driverRequests);
    if (mounted) {
      await _loadData();
    }
  }

  Future<void> _cancelJoinedBooking(BookingModel booking) async {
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
      await _bookingService.updateBookingStatus(
        bookingId: booking.id,
        status: BookingStatus.cancelled,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Join request cancelled successfully.')),
        );
        await _loadData();
      }
    }
  }

  List<RideModel> get _filteredOfferedRides {
    if (_selectedFilter == null) return _offeredRides;
    return _offeredRides.where((r) => r.status == _selectedFilter).toList();
  }

  int _countForStatus(RideStatus? status) {
    if (status == null) return _offeredRides.length;
    return _offeredRides.where((r) => r.status == status).length;
  }

  int get _pendingIncomingCount =>
      _incomingRequests.where((r) => r.status == BookingStatus.pending).length;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rides'),
        automaticallyImplyLeading: !widget.isTab,
        actions: [
          IconButton(
            key: const ValueKey('appbar_offer_ride_btn'),
            onPressed: _openOfferRide,
            icon: Icon(Icons.add_circle_outline_rounded, color: tokens.brandPrimary),
            tooltip: 'Offer a Ride',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Sub-header & TabBar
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
                              "Manage the rides you've offered",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: tokens.textSecondary),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceSm),
                          TextButton.icon(
                            key: const ValueKey('header_offer_ride_btn'),
                            onPressed: _openOfferRide,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('Offer a Ride'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    labelColor: tokens.brandPrimary,
                    unselectedLabelColor: tokens.textSecondary,
                    indicatorColor: tokens.brandPrimary,
                    indicatorWeight: 3,
                    tabs: const [
                      Tab(text: 'Offered Rides'),
                      Tab(text: 'Joined Rides'),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: _isLoading
                  ? const LoadingIndicator(message: 'Loading your rides...')
                  : _hasError
                  ? _buildErrorState()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildOfferedRidesTab(),
                        _buildJoinedRidesTab(),
                      ],
                    ),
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
                  'Unable to Load Rides',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.smallPadding),
                Text(
                  _errorMessage ??
                      'Something went wrong while fetching your rides.',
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
                  onPressed: _loadData,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfferedRidesTab() {
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);
    final maxWidth = ResponsiveLayout.isExpanded(context)
        ? AppConstants.maxWideContentWidth
        : AppConstants.maxContentWidth;
    final filteredRides = _filteredOfferedRides;

    return ResponsiveContentContainer(
      maxWidth: maxWidth,
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPad,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Driver Requests Banner
              _buildIncomingRequestsBanner(),
              const SizedBox(height: AppConstants.defaultPadding),

              // Status Filter Chips
              _buildStatusFilterBar(),
              const SizedBox(height: AppConstants.defaultPadding),

              // Empty or Filtered Ride List
              if (_offeredRides.isEmpty)
                EmptyStateView(
                  icon: Icons.directions_car_outlined,
                  title: 'No Rides Offered Yet',
                  description:
                      'Share empty seats on your daily commute or upcoming trips to split fuel costs.',
                  actionText: 'Offer a Ride',
                  onActionPressed: _openOfferRide,
                )
              else if (filteredRides.isEmpty)
                _buildFilteredEmptyState()
              else
                _buildResponsiveRideGrid(filteredRides),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomingRequestsBanner() {
    final tokens = context.appColors;
    final pending = _pendingIncomingCount;
    final hasPending = pending > 0;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      child: InkWell(
        onTap: _openDriverRequests,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(
              color: hasPending
                  ? tokens.brandPrimary.withValues(alpha: 0.4)
                  : tokens.border,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: hasPending
                    ? tokens.primarySoft
                    : tokens.surfaceSubtle,
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: hasPending ? tokens.brandPrimary : tokens.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Incoming Ride Requests',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasPending
                          ? '$pending pending passenger ${pending == 1 ? 'request' : 'requests'} to review'
                          : 'Review & respond to passenger requests',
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
              const SizedBox(width: AppConstants.spaceSm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: hasPending ? tokens.warningSoft : tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  hasPending ? 'Review ($pending)' : 'Review',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasPending
                        ? tokens.onWarningSoft
                        : tokens.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilterBar() {
    final filters = <(RideStatus?, String)>[
      (null, 'All'),
      (RideStatus.scheduled, 'Scheduled'),
      (RideStatus.ongoing, 'Ongoing'),
      (RideStatus.completed, 'Completed'),
      (RideStatus.cancelled, 'Cancelled'),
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
    required RideStatus? status,
    required String label,
    required int count,
  }) {
    final tokens = context.appColors;
    final selected = _selectedFilter == status;

    return ChoiceChip(
      key: ValueKey('ride_filter_${status?.name ?? 'all'}'),
      label: Text('$label ($count)'),
      selected: selected,
      showCheckmark: false,
      selectedColor: tokens.primarySoft,
      backgroundColor: Theme.of(context).colorScheme.surface,
      side: BorderSide(color: selected ? tokens.brandPrimary : tokens.border),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? tokens.onPrimarySoft : tokens.textSecondary,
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
    final label = _statusLabel(_selectedFilter);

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
            'No $label Rides',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            'You currently have no offered rides with ${label.toLowerCase()} status.',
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
                child: const Text('Show All Rides'),
              ),
              ElevatedButton.icon(
                onPressed: _openOfferRide,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Offer a Ride'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveRideGrid(List<RideModel> rides) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 700;

        if (!useTwoColumns) {
          return Column(
            children: [
              for (int i = 0; i < rides.length; i++) ...[
                _buildRideCard(rides[i]),
                if (i < rides.length - 1)
                  const SizedBox(height: AppConstants.defaultPadding),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < rides.length; i += 2) {
          final first = rides[i];
          final second = i + 1 < rides.length ? rides[i + 1] : null;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildRideCard(first)),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: second != null
                      ? _buildRideCard(second)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          if (i + 2 < rides.length) {
            rows.add(const SizedBox(height: AppConstants.defaultPadding));
          }
        }
        return Column(children: rows);
      },
    );
  }

  Widget _buildRideCard(RideModel ride) {
    final requestsForRide = _incomingRequests
        .where((b) => b.rideId == ride.id)
        .toList();

    return MyRideCard(
      ride: ride,
      rideRequests: requestsForRide,
      onViewDetails: () => _showRideDetailsBottomSheet(ride, requestsForRide),
      onViewRequests: _openDriverRequests,
    );
  }

  void _showRideDetailsBottomSheet(
    RideModel ride,
    List<BookingModel> requestsForRide,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final tokens = sheetContext.appColors;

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
                        child: Text(
                          'Offered Ride Details',
                          style: Theme.of(sheetContext).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: tokens.textPrimary,
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.primarySoft,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusPill,
                          ),
                        ),
                        child: Text(
                          _statusLabel(ride.status),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: tokens.onPrimarySoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Route Box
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
                        Text(
                          'Pickup',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ride.source,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const Divider(height: 18),
                        Text(
                          'Destination',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ride.destination,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Info Rows
                  _buildDetailInfoTile(
                    sheetContext,
                    icon: Icons.schedule_rounded,
                    label: 'Departure',
                    value: Formatters.formatDateTime(ride.departureTime),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  _buildDetailInfoTile(
                    sheetContext,
                    icon: Icons.airline_seat_recline_normal_rounded,
                    label: 'Seat Capacity',
                    value:
                        '${ride.availableSeats} of ${ride.totalSeats} seats available',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  _buildDetailInfoTile(
                    sheetContext,
                    icon: Icons.payments_outlined,
                    label: 'Fare Per Passenger',
                    value: Formatters.formatCurrency(ride.pricePerSeat),
                  ),
                  if (ride.vehicleInfo != null &&
                      ride.vehicleInfo!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    _buildDetailInfoTile(
                      sheetContext,
                      icon: Icons.directions_car_rounded,
                      label: 'Vehicle',
                      value: ride.vehicleInfo!.trim(),
                    ),
                  ],
                  if (ride.notes != null && ride.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    _buildDetailInfoTile(
                      sheetContext,
                      icon: Icons.notes_rounded,
                      label: 'Instructions',
                      value: ride.notes!.trim(),
                    ),
                  ],

                  const SizedBox(height: AppConstants.defaultPadding),

                  // Passenger Requests Section for this ride
                  Text(
                    'Passenger Requests (${requestsForRide.length})',
                    style: Theme.of(sheetContext).textTheme.titleSmall
                        ?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  if (requestsForRide.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      decoration: BoxDecoration(
                        color: tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadius,
                        ),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(
                        'No passengers have requested to join this ride yet.',
                        style: TextStyle(
                          fontSize: 12,
                          color: tokens.textSecondary,
                        ),
                      ),
                    )
                  else
                    Column(
                      children: requestsForRide.map((req) {
                        final badge = _bookingStatusStyle(tokens, req.status);
                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: AppConstants.spaceSm,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadius,
                            ),
                            border: Border.all(color: tokens.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      req.passengerName ?? 'Passenger',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${Formatters.formatSeats(req.seatsBooked)} • ${Formatters.formatCurrency(req.totalPrice)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: tokens.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: AppConstants.defaultPadding),
                  CustomButton(
                    text: 'Manage Passenger Requests',
                    icon: Icons.people_outline_rounded,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openDriverRequests();
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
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

  Widget _buildDetailInfoTile(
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
        children: [
          Icon(icon, size: 17, color: tokens.brandPrimary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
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

  Widget _buildJoinedRidesTab() {
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);
    final maxWidth = ResponsiveLayout.isExpanded(context)
        ? AppConstants.maxWideContentWidth
        : AppConstants.maxContentWidth;

    return ResponsiveContentContainer(
      maxWidth: maxWidth,
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: _joinedBookings.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(horizontalPad),
                children: [
                  EmptyStateView(
                    icon: Icons.confirmation_number_outlined,
                    title: 'No Joined Rides Yet',
                    description:
                        'Search for shared rides heading your way and request a seat.',
                    actionText: 'Find a Ride',
                    onActionPressed: _openFindRide,
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPad,
                  vertical: AppConstants.defaultPadding,
                ),
                itemCount: _joinedBookings.length,
                itemBuilder: (context, index) {
                  return _buildJoinedBookingCard(_joinedBookings[index]);
                },
              ),
      ),
    );
  }

  Widget _buildJoinedBookingCard(BookingModel booking) {
    final tokens = context.appColors;
    final statusStyle = _bookingStatusStyle(tokens, booking.status);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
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
                        Icons.schedule_rounded,
                        size: 15,
                        color: tokens.brandPrimary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.departureTime != null
                              ? Formatters.formatDateTime(
                                  booking.departureTime!,
                                )
                              : 'Requested ${Formatters.formatRelativeTime(booking.requestedAt)}',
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
            Row(
              children: [
                Icon(
                  Icons.trip_origin_rounded,
                  size: 15,
                  color: tokens.brandPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.source ?? 'Pickup Point',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                Icon(Icons.location_on_rounded, size: 15, color: tokens.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.destination ?? 'Drop-off Destination',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${Formatters.formatSeats(booking.seatsBooked)} booked',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Formatters.formatCurrency(booking.totalPrice),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.brandPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (booking.status == BookingStatus.pending) ...[
              const SizedBox(height: AppConstants.spaceSm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _cancelJoinedBooking(booking),
                  style: TextButton.styleFrom(foregroundColor: tokens.error),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Cancel Request'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(RideStatus? status) {
    switch (status) {
      case RideStatus.scheduled:
        return 'Scheduled';
      case RideStatus.ongoing:
        return 'Ongoing';
      case RideStatus.completed:
        return 'Completed';
      case RideStatus.cancelled:
        return 'Cancelled';
      case null:
        return 'All';
    }
  }

  ({Color bg, Color fg, String label}) _bookingStatusStyle(
    AppColorTokens tokens,
    BookingStatus status,
  ) {
    switch (status) {
      case BookingStatus.pending:
        return (
          bg: tokens.warningSoft,
          fg: tokens.onWarningSoft,
          label: 'Pending',
        );
      case BookingStatus.accepted:
        return (
          bg: tokens.primarySoft,
          fg: tokens.onPrimarySoft,
          label: 'Confirmed',
        );
      case BookingStatus.rejected:
        return (
          bg: tokens.errorSoft,
          fg: tokens.onErrorSoft,
          label: 'Rejected',
        );
      case BookingStatus.cancelled:
        return (
          bg: tokens.surfaceSubtle,
          fg: tokens.textSecondary,
          label: 'Cancelled',
        );
    }
  }
}
