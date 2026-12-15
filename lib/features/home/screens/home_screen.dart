import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/widgets/app_navigation_shell.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/booking_model.dart';
import '../../../models/ride_model.dart';
import '../../booking/screens/booking_screen.dart';
import '../../booking/services/booking_service.dart';
import '../../notifications/services/notification_service.dart';
import '../../profile/screens/profile_screen.dart';
import '../../rides/screens/find_ride_screen.dart';
import '../../rides/screens/my_rides_screen.dart';
import '../../rides/services/ride_service.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/main_action_cards.dart';
import '../widgets/quick_search_card.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/upcoming_rides_section.dart';

/// The central Home Dashboard screen featuring an adaptive 4-destination
/// Material 3 navigation shell (bottom NavigationBar on phones, NavigationRail
/// on larger screens), personalized welcome header, prominent Find/Offer Ride
/// action cards, quick search with available routes, and live service-backed
/// upcoming rides and recent bookings previews.
class HomeScreen extends StatefulWidget {
  final RideService? rideService;
  final BookingService? bookingService;
  final NotificationService? notificationService;

  const HomeScreen({
    super.key,
    this.rideService,
    this.bookingService,
    this.notificationService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _currentUserId = 'u_1';

  static const List<AppNavDestination> _destinations = [
    AppNavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavDestination(
      label: 'My Rides',
      icon: Icons.directions_car_outlined,
      selectedIcon: Icons.directions_car_rounded,
    ),
    AppNavDestination(
      label: 'Bookings',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number_rounded,
    ),
    AppNavDestination(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  int _currentIndex = 0;

  List<RideModel> _offeredRides = [];
  List<BookingModel> _userBookings = [];
  int _pendingDriverRequestCount = 0;
  bool _hasUnreadNotifications = false;

  RideService get _rideService =>
      widget.rideService ?? PlaceholderRideService.instance;
  BookingService get _bookingService =>
      widget.bookingService ?? PlaceholderBookingService.instance;
  NotificationService get _notificationService =>
      widget.notificationService ?? PlaceholderNotificationService();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final results = await Future.wait([
      _rideService.getRidesOfferedByDriver(_currentUserId),
      _bookingService.getBookingsForUser(_currentUserId),
      _bookingService.getIncomingRequestsForDriver(_currentUserId),
      _notificationService.getNotifications(_currentUserId),
    ]);

    if (!mounted) return;

    final offeredRides = results[0] as List<RideModel>;
    final userBookings = results[1] as List<BookingModel>;
    final incomingRequests = results[2] as List<BookingModel>;
    final notifications = results[3] as List<Map<String, dynamic>>;

    setState(() {
      _offeredRides = offeredRides;
      _userBookings = userBookings;
      _pendingDriverRequestCount = incomingRequests
          .where((r) => r.status == BookingStatus.pending)
          .length;
      _hasUnreadNotifications = notifications.any((n) => n['is_read'] == false);
    });
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
      _loadDashboardData();
    }
  }

  Future<void> _openRouteAndRefresh(
    String routeName, {
    Object? arguments,
  }) async {
    await Navigator.pushNamed(context, routeName, arguments: arguments);
    if (mounted) {
      await _loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppNavigationShell(
      currentIndex: _currentIndex,
      onDestinationSelected: _onTabSelected,
      destinations: _destinations,
      children: [
        _buildDashboardTab(context),
        const MyRidesScreen(isTab: true),
        const BookingScreen(isTab: true),
        const ProfileScreen(isTab: true),
      ],
    );
  }

  /// Builds the main Home Dashboard tab view.
  Widget _buildDashboardTab(BuildContext context) {
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);
    final maxWidth = ResponsiveLayout.isExpanded(context)
        ? 780.0
        : AppConstants.maxContentWidth;
    final availableRides = _rideService is PlaceholderRideService
        ? (_rideService as PlaceholderRideService).allRides
        : const <RideModel>[];

    return SafeArea(
      child: ResponsiveContentContainer(
        maxWidth: maxWidth,
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: AppConstants.defaultPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A. Personalized Welcome Header
                DashboardHeader(
                  userName: 'Rahul Sharma',
                  subtitle: 'Where would you like to go?',
                  hasUnreadNotifications: _hasUnreadNotifications,
                  onProfileTap: () => _onTabSelected(3),
                  onNotificationsTap: () =>
                      _openRouteAndRefresh(AppRoutes.notifications),
                ),

                const SizedBox(height: AppConstants.largePadding),

                // B. Prominent Main Actions: Find a Ride & Offer a Ride
                MainActionCards(
                  onFindRide: () => _openRouteAndRefresh(AppRoutes.findRide),
                  onOfferRide: () => _openRouteAndRefresh(AppRoutes.offerRide),
                ),

                const SizedBox(height: AppConstants.largePadding),

                // C. Quick Ride Search & Available Routes
                QuickSearchCard(
                  availableRides: availableRides,
                  onSearch: (FindRideArgs args) => _openRouteAndRefresh(
                    AppRoutes.findRide,
                    arguments: args,
                  ),
                ),

                const SizedBox(height: AppConstants.largePadding),

                // D. Upcoming Rides Preview (from Ride & Booking services)
                UpcomingRidesSection(
                  offeredRides: _offeredRides,
                  acceptedBookings: _userBookings,
                  onViewAll: () => _onTabSelected(1),
                  onFindRide: () => _openRouteAndRefresh(AppRoutes.findRide),
                ),

                const SizedBox(height: AppConstants.largePadding),

                // E. Recent Bookings & Pending Driver Requests
                RecentActivitySection(
                  recentBookings: _userBookings,
                  pendingDriverRequestCount: _pendingDriverRequestCount,
                  onViewBookings: () => _onTabSelected(2),
                  onReviewRequests: () =>
                      _openRouteAndRefresh(AppRoutes.driverRequests),
                  onFindRide: () => _openRouteAndRefresh(AppRoutes.findRide),
                ),

                const SizedBox(height: AppConstants.largePadding),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
