import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/services/local_storage_io.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/theme/theme_controller.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/profile/screens/profile_screen.dart';
import 'package:vehicle_pooling_app/features/profile/services/profile_service.dart';
import 'package:vehicle_pooling_app/features/vehicle/services/vehicle_service.dart';
import 'package:vehicle_pooling_app/main.dart';
import 'package:vehicle_pooling_app/models/user_model.dart';
import 'package:vehicle_pooling_app/models/vehicle_model.dart';

class _FakeProfileService implements ProfileService {
  UserModel _user;
  bool shouldFailLoad;
  bool shouldFailUpdate = false;
  Completer<UserModel>? pendingLoad;
  int loadCalls = 0;

  _FakeProfileService({
    UserModel? initialUser,
    this.shouldFailLoad = false,
  }) : _user =
           initialUser ??
           UserModel(
             id: 'u_1',
             name: 'Ananya Verma',
             email: 'ananya.verma@example.com',
             phoneNumber: '+91 99887 76655',
             bio: 'Prefer morning weekday commutes.',
             rating: 4.9,
             totalRidesAsDriver: 11,
             totalRidesAsPassenger: 6,
             createdAt: DateTime(2026, 5, 10),
           );

  @override
  Future<UserModel> getUserProfile(String userId) async {
    loadCalls++;
    if (pendingLoad != null) {
      return pendingLoad!.future;
    }
    if (shouldFailLoad) {
      throw Exception('Profile network error');
    }
    return _user;
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    if (shouldFailUpdate) {
      throw Exception('Save failed');
    }
    _user = user;
    return _user;
  }
}

class _FakeVehicleService implements VehicleService {
  List<VehicleModel> vehicles;
  bool shouldFailLoad;
  int loadCalls = 0;

  _FakeVehicleService({
    List<VehicleModel>? vehicles,
    this.shouldFailLoad = false,
  }) : vehicles =
           vehicles ??
           const [
             VehicleModel(
               id: 'v_test_1',
               ownerId: 'u_1',
               make: 'Toyota',
               model: 'Glanza',
               year: 2024,
               licensePlate: 'KA-02-ZZ-1122',
               color: 'Blue',
               seatsCapacity: 4,
               fuelType: 'Petrol',
               isVerified: true,
             ),
           ];

  @override
  Future<List<VehicleModel>> getVehiclesForUser(String userId) async {
    loadCalls++;
    if (shouldFailLoad) {
      throw Exception('Vehicle fetch failed');
    }
    return vehicles;
  }

  @override
  Future<VehicleModel> registerVehicle(VehicleModel vehicle) async {
    vehicles = [...vehicles, vehicle];
    return vehicle;
  }

  @override
  Future<void> deleteVehicle(String vehicleId) async {
    vehicles = vehicles.where((v) => v.id != vehicleId).toList();
  }
}

Widget _wrapScreen({
  required Widget home,
  ThemeData? theme,
  ThemeController? controller,
}) {
  final effectiveTheme = theme ?? AppTheme.lightTheme;
  if (controller == null) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: effectiveTheme.brightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      home: home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }

  return ThemeScope(
    controller: controller,
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: controller.themeMode,
          home: home,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    ),
  );
}

void main() {
  group('ProfileScreen Data & States', () {
    testWidgets(
      'displays profile details, stats, vehicle summary, and account shortcuts',
      (WidgetTester tester) async {
        final profileService = _FakeProfileService();
        final vehicleService = _FakeVehicleService();

        await tester.pumpWidget(
          _wrapScreen(
            home: ProfileScreen(
              profileService: profileService,
              vehicleService: vehicleService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('My Profile'), findsOneWidget);
        expect(find.text('AV'), findsOneWidget);
        expect(find.text('Ananya Verma'), findsNWidgets(2));
        expect(find.text('ananya.verma@example.com'), findsNWidgets(2));
        expect(find.text('+91 99887 76655'), findsOneWidget);
        expect(find.text('Prefer morning weekday commutes.'), findsNWidgets(2));
        expect(find.text('4.9 ★'), findsOneWidget);
        expect(find.text('11'), findsOneWidget);
        expect(find.text('6'), findsOneWidget);

        expect(find.text('Vehicle Information'), findsOneWidget);
        expect(find.text('Toyota Glanza (2024)'), findsOneWidget);
        expect(find.text('KA-02-ZZ-1122'), findsOneWidget);
        expect(find.text('Petrol • Blue'), findsOneWidget);
        expect(find.text('4 seats'), findsOneWidget);
        expect(find.text('Verified'), findsOneWidget);

        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Account & Mobility Tools'), findsOneWidget);
        expect(find.text('My Vehicles'), findsOneWidget);
        expect(find.text('Driver Requests'), findsOneWidget);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Ride Discussion'), findsOneWidget);
        expect(find.text('Route & Map'), findsOneWidget);
      },
    );

    testWidgets('shows loading indicator while profile request is pending', (
      WidgetTester tester,
    ) async {
      final completer = Completer<UserModel>();
      final profileService = _FakeProfileService()..pendingLoad = completer;

      await tester.pumpWidget(
        _wrapScreen(
          home: ProfileScreen(
            profileService: profileService,
            vehicleService: _FakeVehicleService(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Loading your profile...'), findsOneWidget);

      completer.complete(
        UserModel(
          id: 'u_1',
          name: 'Ananya Verma',
          email: 'ananya@example.com',
          phoneNumber: '+91 99887 76655',
          createdAt: DateTime(2026, 5, 10),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Loading your profile...'), findsNothing);
      expect(find.text('Personal Information'), findsOneWidget);
    });

    testWidgets('shows error state and retries loading profile successfully', (
      WidgetTester tester,
    ) async {
      final profileService = _FakeProfileService(shouldFailLoad: true);
      final vehicleService = _FakeVehicleService();

      await tester.pumpWidget(
        _wrapScreen(
          home: ProfileScreen(
            profileService: profileService,
            vehicleService: vehicleService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Profile'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);

      profileService.shouldFailLoad = false;
      await tester.tap(find.byKey(const ValueKey('profile_retry_button')));
      await tester.pumpAndSettle();

      expect(profileService.loadCalls, 2);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Ananya Verma'), findsNWidgets(2));
    });

    testWidgets(
      'handles empty profile info and empty/failing vehicle list gracefully',
      (WidgetTester tester) async {
        final emptyUser = UserModel(
          id: 'u_empty',
          name: '',
          email: '',
          phoneNumber: '',
          createdAt: DateTime(2026, 5, 10),
        );
        final profileService = _FakeProfileService(initialUser: emptyUser);
        final vehicleService = _FakeVehicleService(shouldFailLoad: true);

        await tester.pumpWidget(
          _wrapScreen(
            home: ProfileScreen(
              userId: 'u_empty',
              profileService: profileService,
              vehicleService: vehicleService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Complete your profile'), findsOneWidget);
        expect(find.text('Could not load registered vehicles.'), findsOneWidget);

        // Retry vehicles with empty list
        vehicleService.shouldFailLoad = false;
        vehicleService.vehicles = const [];
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(
          find.text('No registered vehicles yet. Add a vehicle to offer rides.'),
          findsOneWidget,
        );
      },
    );
  });

  group('Profile Editing & Validation', () {
    testWidgets(
      'validates inputs, cancels cleanly, and saves updated profile fields',
      (WidgetTester tester) async {
        final profileService = _FakeProfileService();

        await tester.pumpWidget(
          _wrapScreen(
            home: ProfileScreen(
              profileService: profileService,
              vehicleService: _FakeVehicleService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open Edit Profile sheet
        await tester.tap(find.byKey(const ValueKey('profile_edit_button')));
        await tester.pumpAndSettle();

        expect(find.text('Edit Profile'), findsNWidgets(2));

        // Invalid inputs trigger validation
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_name_field')),
          '',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_email_field')),
          'invalid-email',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_phone_field')),
          '123',
        );

        final saveBtn = find.byKey(const ValueKey('edit_profile_save_button'));
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(find.text('Full name is required'), findsOneWidget);
        expect(find.text('Enter a valid email address'), findsOneWidget);
        expect(find.text('Enter a valid phone number'), findsOneWidget);

        // Cancel discards changes
        final cancelBtn = find.byKey(
          const ValueKey('edit_profile_cancel_button'),
        );
        await tester.ensureVisible(cancelBtn);
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();

        expect(find.text('Ananya Verma'), findsNWidgets(2));

        // Re-open, enter valid edits, test save failure then recovery
        await tester.tap(find.byKey(const ValueKey('personal_info_edit_button')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_name_field')),
          'Kiran Rao',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_email_field')),
          'kiran.rao@example.com',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_phone_field')),
          '+91 91234 56789',
        );
        await tester.enterText(
          find.byKey(const ValueKey('edit_profile_bio_field')),
          'Evening rides from Whitefield.',
        );

        profileService.shouldFailUpdate = true;
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Could not save profile changes. Please try again.'),
          findsOneWidget,
        );

        // Retry save cleanly
        profileService.shouldFailUpdate = false;
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(find.text('Profile updated successfully'), findsOneWidget);
        expect(find.text('KR'), findsOneWidget);
        expect(find.text('Kiran Rao'), findsNWidgets(2));
        expect(find.text('kiran.rao@example.com'), findsNWidgets(2));
        expect(find.text('+91 91234 56789'), findsOneWidget);
        expect(find.text('Evening rides from Whitefield.'), findsNWidgets(2));
      },
    );
  });

  group('Theme Persistence & Navigation', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('profile_theme_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        for (var i = 0; i < 10; i++) {
          try {
            await tempDir.delete(recursive: true);
            break;
          } on PathAccessException {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
        }
      }
    });

    testWidgets('switches Light, Dark, and System themes and persists across restart', (
      WidgetTester tester,
    ) async {
      final controller = ThemeController(
        storageService: FileStorageService(directory: tempDir),
      );
      await tester.runAsync(() => controller.loadThemeMode());

      await tester.pumpWidget(
        _wrapScreen(
          controller: controller,
          home: ProfileScreen(
            profileService: _FakeProfileService(),
            vehicleService: _FakeVehicleService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active: System Default'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('theme_option_dark')));
      await tester.tap(find.byKey(const ValueKey('theme_option_dark')));
      await tester.pumpAndSettle();
      expect(find.text('Active: Dark Mode'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('theme_option_system')));
      await tester.tap(find.byKey(const ValueKey('theme_option_system')));
      await tester.pumpAndSettle();
      expect(find.text('Active: System Default'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('theme_option_light')));
      await tester.tap(find.byKey(const ValueKey('theme_option_light')));
      await tester.pumpAndSettle();
      expect(find.text('Active: Light Mode'), findsOneWidget);

      final prefsFile = File(
        '${tempDir.path}${Platform.pathSeparator}vehicle_pooling_prefs.json',
      );
      for (var i = 0; i < 40; i++) {
        await tester.pump();
        final persisted = await tester.runAsync(() async {
          if (await prefsFile.exists()) {
            try {
              final raw = await prefsFile.readAsString();
              if (raw.contains('"light"')) return true;
            } catch (_) {
              // File write may still be flushing on Windows.
            }
          }
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return false;
        });
        if (persisted == true) break;
      }

      final restartedController = ThemeController(
        storageService: FileStorageService(directory: tempDir),
      );
      await tester.runAsync(() => restartedController.loadThemeMode());
      expect(restartedController.themeMode, ThemeMode.light);

      await tester.pumpWidget(
        VehiclePoolingApp(themeController: restartedController),
      );
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    });

    testWidgets('navigates to Driver Requests and Manage Vehicles routes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapScreen(
          home: ProfileScreen(
            profileService: _FakeProfileService(),
            vehicleService: _FakeVehicleService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final requestsTile = find.text('Driver Requests');
      await tester.ensureVisible(requestsTile);
      await tester.tap(requestsTile);
      await tester.pumpAndSettle();
      expect(find.text('Incoming Ride Requests'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      final manageBtn = find.text('Manage');
      await tester.ensureVisible(manageBtn);
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      expect(find.text('Honda City (2022)'), findsOneWidget);
    });
  });

  group('Responsive Layout & Theme Rendering', () {
    const viewports = <String, Size>{
      'Small Mobile': Size(320, 568),
      'Standard Mobile': Size(390, 844),
      'Tablet': Size(840, 1024),
      'Desktop': Size(1280, 800),
    };

    for (final entry in viewports.entries) {
      for (final isDark in [false, true]) {
        testWidgets(
          'renders without overflow at ${entry.key} in ${isDark ? 'Dark' : 'Light'} mode',
          (WidgetTester tester) async {
            tester.view.physicalSize = entry.value;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            await tester.pumpWidget(
              _wrapScreen(
                theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                home: ProfileScreen(
                  profileService: _FakeProfileService(),
                  vehicleService: _FakeVehicleService(),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text('My Profile'), findsOneWidget);
            expect(find.text('Appearance'), findsOneWidget);
          },
        );
      }
    }
  });
}
