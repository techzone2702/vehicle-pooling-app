import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Screen displaying user profile details, activity statistics,
/// theme appearance preferences, and quick shortcuts to mobility tools.
class ProfileScreen extends StatelessWidget {
  final bool isTab;

  const ProfileScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final themeController = ThemeScope.maybeOf(context);
    final activeMode = themeController?.themeMode ?? ThemeMode.system;
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: !isTab,
      ),
      body: SafeArea(
        child: ResponsiveContentContainer(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: AppConstants.defaultPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppConstants.spaceSm),
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: tokens.primarySoft,
                    child: Icon(
                      Icons.person,
                      size: 52,
                      color: tokens.brandPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  'Rahul Sharma',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                Text(
                  'rahul.sharma@example.com',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
                ),
                const SizedBox(height: AppConstants.largePadding),

                // Activity Statistics
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.defaultPadding,
                    horizontal: AppConstants.smallPadding,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: _buildStatItem(context, '4.9 ★', 'Rating')),
                      SizedBox(
                        height: 36,
                        child: VerticalDivider(color: tokens.divider),
                      ),
                      Expanded(child: _buildStatItem(context, '18', 'Offered')),
                      SizedBox(
                        height: 36,
                        child: VerticalDivider(color: tokens.divider),
                      ),
                      Expanded(child: _buildStatItem(context, '12', 'Booked')),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                // Verification Badge Card
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: tokens.primarySoft,
                      child: Icon(
                        Icons.verified_user_outlined,
                        color: tokens.brandPrimary,
                      ),
                    ),
                    title: const Text('Identity Verified'),
                    subtitle: const Text('Government ID verified'),
                    trailing: Icon(Icons.check_circle, color: tokens.success),
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                // Appearance / Theme Mode Selector Card
                _ThemePreferenceCard(
                  activeMode: activeMode,
                  onModeSelected: (mode) {
                    themeController?.setThemeMode(mode);
                  },
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                // Account & Mobility Shortcuts
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppConstants.defaultPadding,
                          AppConstants.defaultPadding,
                          AppConstants.defaultPadding,
                          AppConstants.spaceSm,
                        ),
                        child: Text(
                          'Account & Mobility Tools',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: tokens.textPrimary),
                        ),
                      ),
                      _buildNavTile(
                        context,
                        icon: Icons.directions_car_outlined,
                        title: 'My Vehicles',
                        subtitle: 'Manage registered vehicles and seats',
                        routeName: AppRoutes.vehicles,
                      ),
                      const Divider(height: 1, indent: 56),
                      _buildNavTile(
                        context,
                        icon: Icons.notifications_outlined,
                        title: 'Notifications',
                        subtitle: 'Ride updates and booking alerts',
                        routeName: AppRoutes.notifications,
                      ),
                      const Divider(height: 1, indent: 56),
                      _buildNavTile(
                        context,
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Ride Discussion',
                        subtitle: 'Messages with drivers and passengers',
                        routeName: AppRoutes.chat,
                      ),
                      const Divider(height: 1, indent: 56),
                      _buildNavTile(
                        context,
                        icon: Icons.map_outlined,
                        title: 'Route & Map',
                        subtitle: 'Preview pickup routes and map view',
                        routeName: AppRoutes.map,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.largePadding),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    final tokens = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: tokens.brandPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String routeName,
  }) {
    final tokens = context.appColors;
    return ListTile(
      leading: Icon(icon, color: tokens.brandPrimary),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
      onTap: () => Navigator.pushNamed(context, routeName),
    );
  }
}

class _ThemePreferenceCard extends StatelessWidget {
  final ThemeMode activeMode;
  final ValueChanged<ThemeMode> onModeSelected;

  const _ThemePreferenceCard({
    required this.activeMode,
    required this.onModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: tokens.primarySoft,
                  child: Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: tokens.brandPrimary,
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appearance',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                        ),
                      ),
                      Text(
                        'Choose Light, Dark, or follow System theme',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Row(
              children: [
                Expanded(
                  child: _ThemeOptionButton(
                    key: const ValueKey('theme_option_system'),
                    label: 'System',
                    icon: Icons.brightness_auto_rounded,
                    isSelected: activeMode == ThemeMode.system,
                    onTap: () => onModeSelected(ThemeMode.system),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _ThemeOptionButton(
                    key: const ValueKey('theme_option_light'),
                    label: 'Light',
                    icon: Icons.light_mode_rounded,
                    isSelected: activeMode == ThemeMode.light,
                    onTap: () => onModeSelected(ThemeMode.light),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _ThemeOptionButton(
                    key: const ValueKey('theme_option_dark'),
                    label: 'Dark',
                    icon: Icons.dark_mode_rounded,
                    isSelected: activeMode == ThemeMode.dark,
                    onTap: () => onModeSelected(ThemeMode.dark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final bgColor = isSelected ? tokens.primarySoft : tokens.surfaceSubtle;
    final borderColor = isSelected ? tokens.brandPrimary : tokens.border;
    final fgColor = isSelected ? tokens.onPrimarySoft : tokens.textSecondary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label theme',
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(
              vertical: AppConstants.spaceMd,
              horizontal: AppConstants.spaceSm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: fgColor),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: fgColor,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
