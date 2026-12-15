import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/booking_model.dart';
import '../services/booking_service.dart';

/// Screen displaying passenger bookings and joining requests.
/// Features dual tabs: "Sent Requests" for active/pending reservations and
/// "Booking History" for past, completed, rejected, or cancelled requests.
class BookingScreen extends StatefulWidget {
  final bool isTab;

  const BookingScreen({super.key, this.isTab = false});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String _currentUserId = 'u_1';
  bool _isLoading = false;
  List<BookingModel> _userBookings = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
    });

    final bookings = await PlaceholderBookingService.instance
        .getBookingsForUser(_currentUserId);

    if (mounted) {
      setState(() {
        _userBookings = bookings;
        _isLoading = false;
      });
    }
  }

  List<BookingModel> get _activeRequests {
    return _userBookings.where((b) {
      return b.status == BookingStatus.pending ||
          b.status == BookingStatus.accepted;
    }).toList();
  }

  List<BookingModel> get _historyRequests {
    return _userBookings.where((b) {
      return b.status == BookingStatus.rejected ||
          b.status == BookingStatus.cancelled;
    }).toList();
  }

  Future<void> _cancelBooking(BookingModel booking) async {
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
      await PlaceholderBookingService.instance.updateBookingStatus(
        bookingId: booking.id,
        status: BookingStatus.cancelled,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Join request cancelled successfully.')),
        );
        _loadBookings();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        automaticallyImplyLeading: !widget.isTab,
        bottom: TabBar(
          controller: _tabController,
          labelColor: tokens.brandPrimary,
          unselectedLabelColor: tokens.textSecondary,
          indicatorColor: tokens.brandPrimary,
          indicatorWeight: 3,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Flexible(
                    child: Text(
                      'Sent Requests',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_activeRequests.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_activeRequests.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: tokens.onPrimarySoft,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Flexible(
                    child: Text(
                      'Booking History',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_historyRequests.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_historyRequests.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveContentContainer(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildActiveRequestsTab(),
                  _buildHistoryRequestsTab(),
                ],
              ),
            ),
    );
  }

  Widget _buildActiveRequestsTab() {
    if (_activeRequests.isEmpty) {
      return EmptyStateView(
        icon: Icons.bookmark_border_rounded,
        title: 'No Sent Requests',
        description:
            'You haven\'t requested to join any rides yet. Search for available rides and send requests to carpoolers.',
        actionText: 'Find a Ride',
        onActionPressed: () => Navigator.pushNamed(context, AppRoutes.findRide),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: _activeRequests.length,
        itemBuilder: (context, index) {
          final booking = _activeRequests[index];
          return _buildBookingCard(booking, isHistory: false);
        },
      ),
    );
  }

  Widget _buildHistoryRequestsTab() {
    if (_historyRequests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.history_rounded,
        title: 'No Booking History',
        description:
            'Past completed trips, rejected join requests, or cancelled bookings will be safely archived here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: _historyRequests.length,
        itemBuilder: (context, index) {
          final booking = _historyRequests[index];
          return _buildBookingCard(booking, isHistory: true);
        },
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, {required bool isHistory}) {
    final tokens = context.appColors;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    final statusBadge = _buildStatusBadge(context, booking.status);

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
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
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Booking ID and Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        booking.status == BookingStatus.accepted
                            ? Icons.verified_rounded
                            : Icons.bookmark_rounded,
                        size: 18,
                        color: booking.status == BookingStatus.accepted
                            ? tokens.brandPrimary
                            : secondaryColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Booking #${booking.id.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                statusBadge,
              ],
            ),

            const Divider(height: 20),

            // Route Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(
                      Icons.trip_origin_rounded,
                      size: 14,
                      color: tokens.brandPrimary,
                    ),
                    Container(width: 2, height: 22, color: tokens.border),
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: tokens.error,
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.source ?? 'Pickup Point',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        booking.destination ?? 'Drop-off Destination',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Trip Timing & Fare Breakdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: tokens.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            booking.departureTime != null
                                ? Formatters.formatTime(booking.departureTime!)
                                : 'Scheduled',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('•', style: TextStyle(color: tokens.textSecondary)),
                        const SizedBox(width: 8),
                        Text(
                          '${booking.seatsBooked} seat${booking.seatsBooked > 1 ? "s" : ""}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.formatCurrency(booking.totalPrice),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: tokens.brandPrimary,
                    ),
                  ),
                ],
              ),
            ),

            // Passenger/Action details if Pending
            if (booking.status == BookingStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Requested ${Formatters.formatRelativeTime(booking.requestedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => _cancelBooking(booking),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: tokens.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Cancel Request',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (booking.status == BookingStatus.accepted) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tokens.primarySoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: tokens.brandPrimary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Ride confirmed! Be at the pickup spot 5 mins before departure.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: tokens.onPrimarySoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, BookingStatus status) {
    final tokens = context.appColors;
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case BookingStatus.pending:
        bg = tokens.warningSoft;
        fg = tokens.onWarningSoft;
        label = 'Pending';
        icon = Icons.hourglass_top_rounded;
        break;
      case BookingStatus.accepted:
        bg = tokens.primarySoft;
        fg = tokens.onPrimarySoft;
        label = 'Accepted';
        icon = Icons.check_circle_rounded;
        break;
      case BookingStatus.rejected:
        bg = tokens.errorSoft;
        fg = tokens.onErrorSoft;
        label = 'Rejected';
        icon = Icons.cancel_rounded;
        break;
      case BookingStatus.cancelled:
        bg = tokens.surfaceSubtle;
        fg = tokens.textSecondary;
        label = 'Cancelled';
        icon = Icons.block_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
