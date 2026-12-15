import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../services/storage_service.dart';

/// Centralized controller managing application [ThemeMode] (Light, Dark, System)
/// and persisting the selected preference locally via [StorageService].
class ThemeController extends ChangeNotifier {
  final StorageService _storageService;
  ThemeMode _themeMode;
  bool _isLoaded = false;

  ThemeController({
    StorageService? storageService,
    ThemeMode initialMode = ThemeMode.system,
  }) : _storageService = storageService ?? InMemoryStorageService(),
       _themeMode = initialMode;

  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  String get currentModeLabel {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  /// Loads persisted theme mode from local storage.
  Future<void> loadThemeMode() async {
    try {
      final stored = await _storageService.getString(
        AppConstants.themeModeKey,
      );
      _themeMode = _parseThemeMode(stored);
    } catch (_) {
      _themeMode = ThemeMode.system;
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Updates the active [ThemeMode] and persists the choice locally.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storageService.setString(AppConstants.themeModeKey, mode.name);
  }

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}

/// Inherited notifier providing [ThemeController] down the widget tree
/// without requiring external state-management packages.
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope found in context.');
    return scope!.notifier!;
  }

  static ThemeController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeScope>()?.notifier;
  }
}
