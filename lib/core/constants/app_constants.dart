/// Centralized application constants, design tokens, and responsive breakpoints
/// used across the Vehicle Pooling App.
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // App Metadata
  static const String appName = 'Vehicle Pooling';
  static const String appTagline = 'Share rides, reduce emissions, save costs';
  static const String appVersion = '1.0.0';

  // Standardized Spacing Tokens
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double spaceXl = 32.0;

  // Standardized Border Radius Tokens
  static const double radiusSm = 8.0;
  static const double borderRadius = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusPill = 999.0;

  // Elevation Tokens
  static const double cardElevation = 0.0;

  // Responsive Breakpoints & Content Constraints
  static const double compactBreakpoint = 600.0;
  static const double tabletBreakpoint = 840.0;
  static const double maxAuthWidth = 480.0;
  static const double maxContentWidth = 640.0;
  static const double maxWideContentWidth = 960.0;

  // Asset Paths
  static const String imagePath = 'assets/images/';
  static const String iconPath = 'assets/icons/';
  static const String fontPath = 'assets/fonts/';

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String currentUserIdKey = 'current_user_id';
  static const String themeModeKey = 'theme_mode_preference';
}
