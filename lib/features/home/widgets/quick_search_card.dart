import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../models/ride_model.dart';
import '../../rides/screens/find_ride_screen.dart';

/// Quick Ride Search card on the Home Screen, with route inputs, location swap,
/// travel date picker, and clickable route shortcuts derived from real upcoming rides.
class QuickSearchCard extends StatefulWidget {
  final List<RideModel> availableRides;
  final Future<void> Function(FindRideArgs args)? onSearch;

  const QuickSearchCard({
    super.key,
    this.availableRides = const [],
    this.onSearch,
  });

  @override
  State<QuickSearchCard> createState() => _QuickSearchCardState();
}

class _QuickSearchCardState extends State<QuickSearchCard> {
  final _leavingFromController = TextEditingController();
  final _goingToController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _leavingFromController.dispose();
    _goingToController.dispose();
    super.dispose();
  }

  void _swapLocations() {
    final temp = _leavingFromController.text;
    setState(() {
      _leavingFromController.text = _goingToController.text;
      _goingToController.text = temp;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  List<RideModel> get _uniqueUpcomingRoutes {
    final now = DateTime.now();
    final seen = <String>{};
    final routes = <RideModel>[];

    for (final ride in widget.availableRides) {
      if (ride.driverId == 'u_1') continue;
      if (ride.availableSeats <= 0) continue;
      if (!ride.departureTime.isAfter(now)) continue;

      final key =
          '${ride.source.trim().toLowerCase()}|${ride.destination.trim().toLowerCase()}';
      if (seen.add(key)) {
        routes.add(ride);
        if (routes.length == 3) break;
      }
    }
    return routes;
  }

  void _applyRouteShortcut(RideModel ride) {
    setState(() {
      _leavingFromController.text = ride.source;
      _goingToController.text = ride.destination;
      _selectedDate = DateTime(
        ride.departureTime.year,
        ride.departureTime.month,
        ride.departureTime.day,
      );
    });
  }

  void _submitSearch() {
    final args = FindRideArgs(
      source: _leavingFromController.text.trim(),
      destination: _goingToController.text.trim(),
      date: _selectedDate,
    );

    if (widget.onSearch != null) {
      widget.onSearch!(args);
    } else {
      Navigator.pushNamed(context, AppRoutes.findRide, arguments: args);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final routes = _uniqueUpcomingRoutes;

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.route_rounded, color: tokens.brandPrimary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quick Ride Search',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),

          // Connected route fields + Swap action
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spaceMd,
              vertical: AppConstants.spaceXs,
            ),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildInputField(
                        context,
                        controller: _leavingFromController,
                        icon: Icons.trip_origin_rounded,
                        iconColor: tokens.brandPrimary,
                        hintText: 'Leaving from (e.g. Koramangala)',
                      ),
                      Divider(height: 8, color: tokens.divider),
                      _buildInputField(
                        context,
                        controller: _goingToController,
                        icon: Icons.location_on_rounded,
                        iconColor: tokens.error,
                        hintText: 'Going to (e.g. Whitefield)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: _swapLocations,
                  icon: const Icon(Icons.swap_vert_rounded),
                  color: tokens.brandPrimary,
                  tooltip: 'Swap locations',
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.spaceMd),

          // Travel Date Selector
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(color: tokens.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: tokens.brandPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Travel Date',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          Formatters.formatDate(_selectedDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: tokens.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          if (routes.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spaceMd),
            Text(
              'Available Routes',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tokens.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Wrap(
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceSm,
              children: routes.map((ride) {
                final shortSource = ride.source.split(',').first.trim();
                final shortDest = ride.destination.split(',').first.trim();
                return ActionChip(
                  avatar: Icon(
                    Icons.north_east_rounded,
                    size: 14,
                    color: tokens.brandPrimary,
                  ),
                  label: Text(
                    '$shortSource → $shortDest',
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _applyRouteShortcut(ride),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: AppConstants.defaultPadding),

          CustomButton(
            text: 'Search Rides',
            icon: Icons.search_rounded,
            onPressed: _submitSearch,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(
    BuildContext context, {
    required TextEditingController controller,
    required IconData icon,
    required Color iconColor,
    required String hintText,
  }) {
    final tokens = context.appColors;

    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: tokens.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              hintText: hintText,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }
}
