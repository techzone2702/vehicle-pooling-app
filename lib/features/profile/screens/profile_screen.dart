import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/user_model.dart';
import '../../../models/vehicle_model.dart';
import '../../vehicle/services/vehicle_service.dart';
import '../services/profile_service.dart';
import '../widgets/account_tools_card.dart';
import '../widgets/appearance_settings_card.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/personal_info_card.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/vehicle_summary_card.dart';

/// Displays the signed-in user's profile, personal details, registered vehicles,
/// appearance settings, and shortcuts to active account/mobility screens.
class ProfileScreen extends StatefulWidget {
  final bool isTab;
  final String userId;
  final ProfileService? profileService;
  final VehicleService? vehicleService;

  const ProfileScreen({
    super.key,
    this.isTab = false,
    this.userId = 'u_1',
    this.profileService,
    this.vehicleService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileService _profileService;
  late final VehicleService _vehicleService;

  UserModel? _user;
  bool _isLoadingProfile = true;
  String? _profileError;

  List<VehicleModel> _vehicles = const [];
  bool _isLoadingVehicles = true;
  String? _vehicleError;

  @override
  void initState() {
    super.initState();
    _profileService =
        widget.profileService ?? PlaceholderProfileService.instance;
    _vehicleService =
        widget.vehicleService ?? PlaceholderVehicleService.instance;
    _loadAll();
  }

  Future<void> _loadAll({bool showLoading = true}) async {
    await Future.wait([
      _loadProfile(showLoading: showLoading),
      _loadVehicles(showLoading: showLoading),
    ]);
  }

  Future<void> _loadProfile({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoadingProfile = true;
        _profileError = null;
      });
    }

    try {
      final profile = await _profileService.getUserProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        _user = profile;
        _isLoadingProfile = false;
        _profileError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingProfile = false;
        _profileError = 'Unable to load your profile right now.';
      });
    }
  }

  Future<void> _loadVehicles({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoadingVehicles = true;
        _vehicleError = null;
      });
    }

    try {
      final vehicles = await _vehicleService.getVehiclesForUser(widget.userId);
      if (!mounted) return;
      setState(() {
        _vehicles = vehicles;
        _isLoadingVehicles = false;
        _vehicleError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingVehicles = false;
        _vehicleError = 'Could not load registered vehicles.';
      });
    }
  }

  Future<void> _openEditProfile() async {
    final currentUser = _user;
    if (currentUser == null) return;

    final updated = await EditProfileSheet.show(
      context,
      user: currentUser,
      onSave: _profileService.updateProfile,
    );

    if (updated == null || !mounted) return;

    setState(() {
      _user = updated;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openVehicles() async {
    await Navigator.pushNamed(context, AppRoutes.vehicles);
    if (!mounted) return;
    await _loadVehicles(showLoading: false);
  }

  bool _isProfileIncomplete(UserModel user) {
    return user.name.trim().isEmpty && user.email.trim().isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeScope.maybeOf(context);
    final activeMode = themeController?.themeMode ?? ThemeMode.system;
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);
    final isExpanded = ResponsiveLayout.isExpanded(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: !widget.isTab,
      ),
      body: SafeArea(
        child: ResponsiveContentContainer(
          maxWidth: isExpanded
              ? AppConstants.maxWideContentWidth
              : AppConstants.maxContentWidth,
          child: _buildBody(context, activeMode, themeController, horizontalPad),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeMode activeMode,
    ThemeController? themeController,
    double horizontalPad,
  ) {
    if (_isLoadingProfile && _user == null) {
      return const LoadingIndicator(message: 'Loading your profile...');
    }

    if (_profileError != null && _user == null) {
      return _ProfileErrorState(
        message: _profileError!,
        onRetry: _loadAll,
        appearanceCard: AppearanceSettingsCard(
          activeMode: activeMode,
          onModeSelected: (mode) => themeController?.setThemeMode(mode),
        ),
        horizontalPadding: horizontalPad,
      );
    }

    final user = _user!;
    final isMissingDetails = _isProfileIncomplete(user);

    final profileColumnChildren = <Widget>[
      if (isMissingDetails)
        Card(
          margin: EdgeInsets.zero,
          child: EmptyStateView(
            icon: Icons.person_outline_rounded,
            title: 'Complete your profile',
            description:
                'Add your name and contact details so drivers and co-riders know who they are travelling with.',
            actionText: 'Edit Profile',
            onActionPressed: _openEditProfile,
          ),
        )
      else ...[
        ProfileHeaderCard(
          user: user,
          onEditProfile: _openEditProfile,
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        PersonalInfoCard(
          user: user,
          onEdit: _openEditProfile,
        ),
      ],
    ];

    final settingsColumnChildren = <Widget>[
      VehicleSummaryCard(
        vehicles: _vehicles,
        isLoading: _isLoadingVehicles,
        errorMessage: _vehicleError,
        onManageVehicles: _openVehicles,
        onRetry: _loadVehicles,
      ),
      const SizedBox(height: AppConstants.defaultPadding),
      AppearanceSettingsCard(
        activeMode: activeMode,
        onModeSelected: (mode) => themeController?.setThemeMode(mode),
      ),
      const SizedBox(height: AppConstants.defaultPadding),
      AccountToolsCard(
        onReturnedFromVehicles: () => _loadVehicles(showLoading: false),
      ),
    ];

    return RefreshIndicator(
      onRefresh: () => _loadAll(showLoading: false),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useTwoColumns = constraints.maxWidth >= 760;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: AppConstants.defaultPadding,
            ),
            child: useTwoColumns
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: profileColumnChildren,
                        ),
                      ),
                      const SizedBox(width: AppConstants.defaultPadding),
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: settingsColumnChildren,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...profileColumnChildren,
                      const SizedBox(height: AppConstants.defaultPadding),
                      ...settingsColumnChildren,
                      const SizedBox(height: AppConstants.spaceMd),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ProfileErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function({bool showLoading}) onRetry;
  final Widget appearanceCard;
  final double horizontalPadding;

  const _ProfileErrorState({
    required this.message,
    required this.onRetry,
    required this.appearanceCard,
    required this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppConstants.largePadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.largePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: tokens.errorSoft,
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: 32,
                      color: tokens.onErrorSoft,
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Text(
                    'Unable to Load Profile',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  ElevatedButton.icon(
                    key: const ValueKey('profile_retry_button'),
                    onPressed: () => onRetry(showLoading: true),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          appearanceCard,
        ],
      ),
    );
  }
}
