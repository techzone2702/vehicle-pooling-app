import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../rides/screens/find_ride_screen.dart';

/// Quick Search section on the dashboard for instant route and date queries.
class QuickSearchCard extends StatefulWidget {
  const QuickSearchCard({super.key});

  @override
  State<QuickSearchCard> createState() => _QuickSearchCardState();
}

class _QuickSearchCardState extends State<QuickSearchCard> {
  final _leavingFromController = TextEditingController(
    text: 'Koramangala, Bengaluru',
  );
  final _goingToController = TextEditingController(
    text: 'Whitefield Tech Park',
  );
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

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: tokens.border),
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.saved_search_rounded,
                color: tokens.brandPrimary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quick Ride Search',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.defaultPadding),

          // Route Inputs with Swap Icon
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    // Leaving From
                    _buildInputField(
                      context,
                      controller: _leavingFromController,
                      icon: Icons.my_location_rounded,
                      iconColor: tokens.brandPrimary,
                      hintText: 'Leaving From',
                    ),
                    const Divider(height: 12),
                    // Going To
                    _buildInputField(
                      context,
                      controller: _goingToController,
                      icon: Icons.location_on_rounded,
                      iconColor: tokens.error,
                      hintText: 'Going To',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _swapLocations,
                icon: const Icon(Icons.swap_vert_rounded),
                color: tokens.brandPrimary,
                tooltip: 'Swap locations',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Travel Date Selector
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(color: tokens.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: tokens.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Travel Date',
                          style: TextStyle(
                            fontSize: 10,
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
                            fontWeight: FontWeight.bold,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_drop_down, color: tokens.textSecondary),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.defaultPadding),

          // Search Rides Button
          CustomButton(
            text: 'Search Rides',
            icon: Icons.search_rounded,
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.findRide,
                arguments: FindRideArgs(
                  source: _leavingFromController.text.trim(),
                  destination: _goingToController.text.trim(),
                  date: _selectedDate,
                ),
              );
            },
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
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
            ),
          ),
        ),
      ],
    );
  }
}
