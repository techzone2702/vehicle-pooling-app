import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/utils/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = createLocalStorageService();
  final themeController = ThemeController(storageService: storageService);
  await themeController.loadThemeMode();

  runApp(VehiclePoolingApp(themeController: themeController));
}

/// Root widget of the Vehicle Pooling application.
class VehiclePoolingApp extends StatefulWidget {
  final ThemeController? themeController;

  const VehiclePoolingApp({super.key, this.themeController});

  @override
  State<VehiclePoolingApp> createState() => _VehiclePoolingAppState();
}

class _VehiclePoolingAppState extends State<VehiclePoolingApp> {
  late ThemeController _themeController;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.themeController == null;
    _themeController = widget.themeController ?? ThemeController();
  }

  @override
  void didUpdateWidget(covariant VehiclePoolingApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.themeController != oldWidget.themeController) {
      if (_ownsController) {
        _themeController.dispose();
      }
      _ownsController = widget.themeController == null;
      _themeController = widget.themeController ?? ThemeController();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _themeController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _themeController.themeMode,
            initialRoute: AppRoutes.welcome,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
