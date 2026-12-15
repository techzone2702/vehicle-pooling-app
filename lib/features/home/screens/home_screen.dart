import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_navigation_shell.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../booking/screens/booking_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../rides/screens/my_rides_screen.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/main_action_cards.dart';
import '../widgets/quick_search_card.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/upcoming_rides_section.dart';
import '../widgets/welcome_banner.dart';

/// The central Home Dashboard screen featuring an adaptive 4-destination
/// Material 3 navigation shell (bottom NavigationBar on phones, NavigationRail
/// on larger screens), dynamic top header, welcome banner, prominent Find/Offer
/// Ride actions, quick search shortcut, upcoming rides feed, and recent activity.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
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
        ? 760.0
        : AppConstants.maxContentWidth;

    return SafeArea(
      child: ResponsiveContentContainer(
        maxWidth: maxWidth,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPad,
            vertical: AppConstants.defaultPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header: User Greeting, Avatar, Notification Bell
              DashboardHeader(
                userName: 'Rahul Sharma',
                onProfileTap: () => _onTabSelected(3),
              ),

              const SizedBox(height: AppConstants.defaultPadding),

              // Main Welcome Section
              const WelcomeBanner(),

              const SizedBox(height: AppConstants.largePadding),

              // Two Main Action Cards: Offer a Ride & Find a Ride
              const MainActionCards(),

              const SizedBox(height: AppConstants.largePadding),

              // Quick Search Section
              const QuickSearchCard(),

              const SizedBox(height: AppConstants.largePadding),

              // Upcoming Rides Section
              UpcomingRidesSection(
                onViewAll: () => _onTabSelected(1),
                hasRides: true,
              ),

              const SizedBox(height: AppConstants.largePadding),

              // Recent Activity Section
              const RecentActivitySection(),

              const SizedBox(height: AppConstants.largePadding),
            ],
          ),
        ),
      ),
    );
  }
}
