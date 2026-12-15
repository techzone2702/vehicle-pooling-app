import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_theme_extensions.dart';

/// Descriptor for a top-level navigation destination.
class AppNavDestination {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? tooltip;

  const AppNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.tooltip,
  });
}

/// Adaptive navigation shell rendering a Material 3 [NavigationBar] on mobile
/// and a responsive [NavigationRail] on larger screens, while preserving tab state
/// via [IndexedStack] with a restrained fade transition.
class AppNavigationShell extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AppNavDestination> destinations;
  final List<Widget> children;

  const AppNavigationShell({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.children,
  }) : assert(destinations.length == children.length);

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
  }

  @override
  void didUpdateWidget(covariant AppNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _fadeController.forward(from: 0.35);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= AppConstants.tabletBreakpoint;
    final extendRail = width >= 1120;
    final tokens = context.appColors;

    final bodyContent = FadeTransition(
      opacity: _fadeAnimation,
      child: IndexedStack(
        index: widget.currentIndex,
        children: widget.children,
      ),
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: widget.currentIndex,
                onDestinationSelected: widget.onDestinationSelected,
                extended: extendRail,
                minExtendedWidth: 210,
                labelType: extendRail
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                leading: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: AppConstants.defaultPadding,
                    horizontal: extendRail ? AppConstants.defaultPadding : 0,
                  ),
                  child: _RailBrandHeader(extended: extendRail),
                ),
                destinations: widget.destinations
                    .map(
                      (d) => NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                    )
                    .toList(),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: tokens.divider),
            Expanded(child: bodyContent),
          ],
        ),
      );
    }

    return Scaffold(
      body: bodyContent,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: tokens.border, width: 1)),
          boxShadow: [
            BoxShadow(
              color: tokens.shadow,
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: widget.currentIndex,
            onDestinationSelected: widget.onDestinationSelected,
            destinations: widget.destinations
                .map(
                  (d) => NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                    tooltip: d.tooltip,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _RailBrandHeader extends StatelessWidget {
  final bool extended;

  const _RailBrandHeader({required this.extended});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    final badge = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tokens.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Icon(
        Icons.directions_car_filled_rounded,
        color: tokens.brandPrimary,
        size: 22,
      ),
    );

    if (!extended) return badge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        const SizedBox(width: AppConstants.spaceMd),
        Flexible(
          child: Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
