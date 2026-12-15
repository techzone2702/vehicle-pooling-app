import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/constants/app_colors.dart';
import 'package:vehicle_pooling_app/core/services/local_storage_io.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme_extensions.dart';
import 'package:vehicle_pooling_app/core/theme/theme_controller.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/authentication/screens/login_screen.dart';
import 'package:vehicle_pooling_app/features/authentication/screens/welcome_screen.dart';
import 'package:vehicle_pooling_app/features/booking/screens/booking_screen.dart';
import 'package:vehicle_pooling_app/features/home/screens/home_screen.dart';
import 'package:vehicle_pooling_app/features/profile/screens/profile_screen.dart';
import 'package:vehicle_pooling_app/features/rides/screens/find_ride_screen.dart';
import 'package:vehicle_pooling_app/features/rides/screens/my_rides_screen.dart';
import 'package:vehicle_pooling_app/features/rides/screens/offer_ride_screen.dart';
import 'package:vehicle_pooling_app/main.dart';

void main() {
  group('Design System & Theme Tokens', () {
    test('Light and dark themes configure required brand and surface colors', () {
      final light = AppTheme.lightTheme;
      final dark = AppTheme.darkTheme;

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);

      expect(light.colorScheme.primary, AppColors.primary);
      expect(light.scaffoldBackgroundColor, AppColors.backgroundLight);
      expect(light.colorScheme.surface, AppColors.surfaceLight);

      expect(dark.scaffoldBackgroundColor, AppColors.backgroundDark);
      expect(dark.colorScheme.surface, AppColors.surfaceDark);

      final lightTokens = light.extension<AppColorTokens>();
      final darkTokens = dark.extension<AppColorTokens>();
      expect(lightTokens, isNotNull);
      expect(darkTokens, isNotNull);
      expect(lightTokens!.brandPrimary, const Color(0xFF16A36A));
      expect(lightTokens.brandPrimaryDark, const Color(0xFF0F8052));
    });
  });

  group('Theme Controller & Local Persistence', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('vp_theme_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Theme preference persists on disk and survives simulated restart', () async {
      final storage1 = FileStorageService(directory: tempDir);
      final controller1 = ThemeController(storageService: storage1);
      await controller1.loadThemeMode();
      expect(controller1.themeMode, ThemeMode.system);

      await controller1.setThemeMode(ThemeMode.dark);
      expect(controller1.themeMode, ThemeMode.dark);

      // Simulate cold app restart with fresh storage & controller instances
      final storage2 = FileStorageService(directory: tempDir);
      final controller2 = ThemeController(storageService: storage2);
      await controller2.loadThemeMode();
      expect(controller2.themeMode, ThemeMode.dark);

      await controller2.setThemeMode(ThemeMode.light);

      final storage3 = FileStorageService(directory: tempDir);
      final controller3 = ThemeController(storageService: storage3);
      await controller3.loadThemeMode();
      expect(controller3.themeMode, ThemeMode.light);
    });

    testWidgets(
      'ProfileScreen theme selector switches Light, Dark, and System modes live and persists',
      (WidgetTester tester) async {
        final storage = FileStorageService(directory: tempDir);
        final controller = ThemeController(storageService: storage);
        await tester.runAsync(() => controller.loadThemeMode());

        await tester.pumpWidget(
          ThemeScope(
            controller: controller,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                return MaterialApp(
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: controller.themeMode,
                  home: const HomeScreen(),
                  onGenerateRoute: AppRoutes.onGenerateRoute,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Profile tab
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(find.text('Appearance'), findsOneWidget);

        // Select Dark theme
        final darkBtn = find.byKey(const ValueKey('theme_option_dark'));
        await tester.ensureVisible(darkBtn);
        await tester.tap(darkBtn);
        await tester.pumpAndSettle();

        MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, ThemeMode.dark);

        // Select Light theme
        final lightBtn = find.byKey(const ValueKey('theme_option_light'));
        await tester.ensureVisible(lightBtn);
        await tester.tap(lightBtn);
        await tester.pumpAndSettle();

        app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, ThemeMode.light);

        // Select System theme
        final systemBtn = find.byKey(const ValueKey('theme_option_system'));
        await tester.ensureVisible(systemBtn);
        await tester.tap(systemBtn);
        await tester.pumpAndSettle();

        app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, ThemeMode.system);

        // Verify persistence after switching back to Dark and restarting
        await tester.ensureVisible(darkBtn);
        await tester.tap(darkBtn);
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );

        final restartedController = ThemeController(
          storageService: FileStorageService(directory: tempDir),
        );
        await tester.runAsync(() => restartedController.loadThemeMode());
        expect(restartedController.themeMode, ThemeMode.dark);

        await tester.pumpWidget(
          VehiclePoolingApp(themeController: restartedController),
        );
        await tester.pumpAndSettle();
        final restartedApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        expect(restartedApp.themeMode, ThemeMode.dark);
      },
    );
  });

  group('Navigation Architecture & Named Routes', () {
    testWidgets('HomeScreen preserves tab state via IndexedStack when switching tabs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      );
      await tester.pumpAndSettle();

      // Edit Quick Search source text on Home tab
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.first, 'Custom Origin Hub');
      await tester.pumpAndSettle();

      // Switch to Profile, then back to Home
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('My Profile'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      // State in Home tab is preserved
      expect(find.text('Custom Origin Hub'), findsOneWidget);
    });

    testWidgets('All named routes generate valid destination screens', (
      WidgetTester tester,
    ) async {
      const routeExpectations = <String, String>{
        AppRoutes.welcome: 'Smart Commute,\nShared Journeys',
        AppRoutes.login: 'Welcome Back!',
        AppRoutes.register: 'Join Vehicle Pooling',
        AppRoutes.home: 'Where would you like to go?',
        AppRoutes.findRide: 'Find a Ride',
        AppRoutes.offerRide: 'Offer a Ride',
        AppRoutes.myRides: 'My Rides',
        AppRoutes.booking: 'My Bookings',
        AppRoutes.profile: 'My Profile',
        AppRoutes.vehicles: 'My Vehicles',
        AppRoutes.notifications: 'Notifications',
        AppRoutes.driverRequests: 'Incoming Ride Requests',
        AppRoutes.chat: 'Ride Discussion',
        AppRoutes.map: 'Route & Map',
        AppRoutes.rides: 'Available Rides',
      };

      for (final entry in routeExpectations.entries) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(entry.key),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            initialRoute: entry.key,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(entry.value),
          findsWidgets,
          reason: 'Expected route ${entry.key} to render "${entry.value}"',
        );
      }
    });

    testWidgets('ProfileScreen provides navigation to Vehicles, Notifications, Chat, and Map', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProfileScreen(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      );
      await tester.pumpAndSettle();

      for (final target in [
        ('My Vehicles', 'Honda City (2022)'),
        ('Notifications', 'New Ride Request'),
        ('Ride Discussion', 'Type a message...'),
        ('Route & Map', 'Google Maps Integration'),
      ]) {
        final tile = find.text(target.$1);
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.text(target.$2), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });
  });

  group('Responsive Breakpoints & Overflow Verification', () {
    const viewports = <String, Size>{
      'Small Android Phone': Size(320, 568),
      'Standard Android Phone': Size(390, 844),
      'Large Phone': Size(430, 932),
      'Tablet': Size(840, 1024),
      'Desktop / Web': Size(1280, 800),
    };

    for (final entry in viewports.entries) {
      testWidgets(
        'HomeScreen adapts navigation shell without overflow on ${entry.key} (${entry.value.width.toInt()}x${entry.value.height.toInt()})',
        (WidgetTester tester) async {
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.darkTheme,
              home: const HomeScreen(),
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          if (entry.value.width >= 840) {
            expect(find.byType(NavigationRail), findsOneWidget);
            expect(find.byType(NavigationBar), findsNothing);
          } else {
            expect(find.byType(NavigationBar), findsOneWidget);
            expect(find.byType(NavigationRail), findsNothing);
          }

          // Switch through all 4 destinations and verify zero overflow
          for (final label in ['My Rides', 'Bookings', 'Profile', 'Home']) {
            await tester.tap(find.text(label));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }

    testWidgets(
      'Core screens render cleanly without overflow on Small Phone (320x568) in Dark Mode',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final screens = <Widget>[
          const WelcomeScreen(),
          const LoginScreen(),
          const FindRideScreen(),
          const OfferRideScreen(),
          const MyRidesScreen(),
          const BookingScreen(),
          const ProfileScreen(),
        ];

        for (final screen in screens) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.darkTheme,
              home: screen,
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
