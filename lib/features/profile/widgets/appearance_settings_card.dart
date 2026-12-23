import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// Theme selector card for switching between System Default, Light Mode, and Dark Mode.
class AppearanceSettingsCard extends StatelessWidget {
  final ThemeMode activeMode;
  final ValueChanged<ThemeMode> onModeSelected;

  const AppearanceSettingsCard({
    super.key,
    required this.activeMode,
    required this.onModeSelected,
  });

  String get _activeModeLabel {
    switch (activeMode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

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
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Active: $_activeModeLabel',
                        style: theme.textTheme.bodySmall?.copyWith(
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
                  child: _ThemeOptionTile(
                    key: const ValueKey('theme_option_system'),
                    label: 'System',
                    icon: Icons.brightness_auto_rounded,
                    isSelected: activeMode == ThemeMode.system,
                    onTap: () => onModeSelected(ThemeMode.system),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _ThemeOptionTile(
                    key: const ValueKey('theme_option_light'),
                    label: 'Light',
                    icon: Icons.light_mode_rounded,
                    isSelected: activeMode == ThemeMode.light,
                    onTap: () => onModeSelected(ThemeMode.light),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _ThemeOptionTile(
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

class _ThemeOptionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionTile({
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
