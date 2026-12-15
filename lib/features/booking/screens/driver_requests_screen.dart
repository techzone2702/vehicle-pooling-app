import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/booking_model.dart';
import '../services/booking_service.dart';

/// Screen for drivers to inspect and manage incoming ride joining requests.
/// Allows drivers to accept or reject pending requests with live seat deduction.
class DriverRequestsScreen extends StatefulWidget {
  const DriverRequestsScreen({super.key});

  @override
  State<DriverRequestsScreen> createState() => _DriverRequestsScreenState();
}

class _DriverRequestsScreenState extends State<DriverRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String _driverId = 'u_1';
  bool _isLoading = false;
  List<BookingModel> _incomingRequests = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
    });

    final requests = await PlaceholderBookingService.instance
        .getIncomingRequestsForDriver(_driverId);

    if (mounted) {
      setState(() {
        _incomingRequests = requests;
        _isLoading = false;
      });
    }
  }

  List<BookingModel> get _pendingRequests {
    return _incomingRequests.where((r) {
      return r.status == BookingStatus.pending;
    }).toList();
  }

  List<BookingModel> get _processedRequests {
    return _incomingRequests.where((r) {
      return r.status != BookingStatus.pending;
    }).toList();
  }

  Future<void> _acceptRequest(BookingModel request) async {
    try {
      await PlaceholderBookingService.instance.acceptBookingRequest(request.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Accepted join request from ${request.passengerName ?? "passenger"}. Seat allocated!',
            ),
            backgroundColor: AppColors.primary,
          ),
        );
        _loadRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(BookingModel request) async {
    final tokens = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline Request'),
        content: Text(
          'Are you sure you want to decline the join request from ${request.passengerName ?? "this passenger"}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: tokens.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Decline Request'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await PlaceholderBookingService.instance.rejectBookingRequest(
          request.id,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Declined request from ${request.passengerName ?? "passenger"}.',
              ),
            ),
          );
          _loadRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incoming Ride Requests'),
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
                  const Text('Pending'),
                  if (_pendingRequests.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.warningSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_pendingRequests.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: tokens.onWarningSoft,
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
                  const Text('Processed'),
                  if (_processedRequests.isNotEmpty) ...[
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
                        '${_processedRequests.length}',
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
                children: [_buildPendingTab(), _buildProcessedTab()],
              ),
            ),
    );
  }

  Widget _buildPendingTab() {
    if (_pendingRequests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.mark_email_read_outlined,
        title: 'No Pending Requests',
        description:
            'You have answered all passenger join requests. When passengers request to join your offered rides, they will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: _pendingRequests.length,
        itemBuilder: (context, index) {
          final request = _pendingRequests[index];
          return _buildDriverRequestCard(request, isPending: true);
        },
      ),
    );
  }

  Widget _buildProcessedTab() {
    if (_processedRequests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.history_rounded,
        title: 'No Processed Requests',
        description:
            'Records of accepted, confirmed, or declined passenger requests will be listed here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: _processedRequests.length,
        itemBuilder: (context, index) {
          final request = _processedRequests[index];
          return _buildDriverRequestCard(request, isPending: false);
        },
      ),
    );
  }

  Widget _buildDriverRequestCard(
    BookingModel request, {
    required bool isPending,
  }) {
    final tokens = context.appColors;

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
            // Top Row: Passenger Profile Info & Status Badge
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: tokens.primarySoft,
                  child: Text(
                    (request.passengerName?.isNotEmpty ?? false)
                        ? request.passengerName![0].toUpperCase()
                        : 'P',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: tokens.brandPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.passengerName ?? 'Verified Passenger',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 12,
                            color: tokens.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              request.passengerPhone ?? '+91 98765 00000',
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
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(context, request.status),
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
                    Container(width: 2, height: 20, color: tokens.border),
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
                        request.source ?? 'Pickup Point',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        request.destination ?? 'Drop-off Point',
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

            const SizedBox(height: 12),

            // Metrics row: Requested seats, Fare contribution, departure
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
                          Icons.airline_seat_recline_normal_rounded,
                          size: 14,
                          color: tokens.brandPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${request.seatsBooked} seat${request.seatsBooked > 1 ? "s" : ""}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('•', style: TextStyle(color: tokens.border)),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: tokens.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            request.departureTime != null
                                ? Formatters.formatTime(request.departureTime!)
                                : 'Scheduled',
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
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.formatCurrency(request.totalPrice),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: tokens.brandPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Time requested
            Text(
              'Requested ${Formatters.formatRelativeTime(request.requestedAt)}',
              style: TextStyle(fontSize: 11, color: tokens.textSecondary),
            ),

            // Action Buttons for Pending requests
            if (isPending) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.error,
                        side: BorderSide(color: tokens.error),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _rejectRequest(request),
                      child: const Text(
                        'Decline',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Accept',
                      height: 42,
                      onPressed: () => _acceptRequest(request),
                    ),
                  ),
                ],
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
        label = 'Declined';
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
