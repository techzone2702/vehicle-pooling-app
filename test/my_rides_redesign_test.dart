import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/booking/services/booking_service.dart';
import 'package:vehicle_pooling_app/features/rides/screens/my_rides_screen.dart';
import 'package:vehicle_pooling_app/features/rides/services/ride_service.dart';
import 'package:vehicle_pooling_app/features/rides/widgets/my_ride_card.dart';
import 'package:vehicle_pooling_app/models/ride_model.dart';

class _StubRideService implements RideService {
  Future<List<RideModel>> Function(String driverId)? onGetOffered;

  @override
  Future<List<RideModel>> getRidesOfferedByDriver(String driverId) =>
      onGetOffered!(driverId);

  @override
  Future<RideModel> createRide(RideModel ride) => throw UnimplementedError();

  @override
  Future<RideModel?> getRideById(String rideId) async => null;

  @override
  Future<List<RideModel>> searchRides({
    required String source,
    required String destination,
    required DateTime date,
    String? currentUserId,
  }) async => [];

  @override
  Future<RideSearchResult> searchRidesDetailed({
    required String source,
    required String destination,
    required DateTime date,
    String? currentUserId,
  }) => throw UnimplementedError();

  @override
  Future<bool> updateAvailableSeats({
    required String rideId,
    required int seatsToDeduct,
  }) async => false;
}

void main() {
  setUp(() {
    PlaceholderRideService.instance.resetMockRides();
    PlaceholderBookingService.instance.resetMockBookings();
  });

  group('MyRidesScreen Redesign Tests', () {
    testWidgets(
      'Displays header, real offered rides from RideService, status filter counts, and filters rides accurately',
      (WidgetTester tester) async {
        final now = DateTime.now();
        PlaceholderRideService.instance.resetMockRides([
          RideModel(
            id: 'r_sched',
            driverId: 'u_1',
            vehicleId: 'v_1',
            source: 'Downtown Metro Station',
            destination: 'Tech Park Campus',
            departureTime: now.add(const Duration(hours: 2)),
            availableSeats: 3,
            totalSeats: 4,
            pricePerSeat: 150,
            vehicleInfo: 'Honda City • KA-01-AB-1234',
            notes: 'Meet near Gate 2',
            status: RideStatus.scheduled,
            createdAt: now,
          ),
          RideModel(
            id: 'r_ongoing',
            driverId: 'u_1',
            vehicleId: 'v_2',
            source: 'Indiranagar 100ft Road',
            destination: 'Electronic City Phase 1',
            departureTime: now.add(const Duration(minutes: 20)),
            availableSeats: 1,
            totalSeats: 4,
            pricePerSeat: 180,
            vehicleInfo: 'Hyundai Creta • KA-05-MN-9876',
            status: RideStatus.ongoing,
            createdAt: now,
          ),
          RideModel(
            id: 'r_comp',
            driverId: 'u_1',
            vehicleId: 'v_1',
            source: 'MG Road Metro',
            destination: 'Whitefield',
            departureTime: now.subtract(const Duration(days: 1)),
            availableSeats: 0,
            totalSeats: 4,
            pricePerSeat: 140,
            vehicleInfo: 'Honda City • KA-01-AB-1234',
            status: RideStatus.completed,
            createdAt: now.subtract(const Duration(days: 2)),
          ),
        ]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MyRidesScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Header & Subtitle
        expect(find.text('My Rides'), findsOneWidget);
        expect(find.text("Manage the rides you've offered"), findsOneWidget);

        // Filter chip counts match actual service data
        expect(find.text('All (3)'), findsOneWidget);
        expect(find.text('Scheduled (1)'), findsOneWidget);
        expect(find.text('Ongoing (1)'), findsOneWidget);
        expect(find.text('Completed (1)'), findsOneWidget);
        expect(find.text('Cancelled (0)'), findsOneWidget);
        expect(find.byType(MyRideCard), findsNWidgets(3));

        // Filter to Scheduled
        await tester.tap(find.byKey(const ValueKey('ride_filter_scheduled')));
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsOneWidget);
        expect(find.text('Downtown Metro Station'), findsOneWidget);
        expect(find.text('MG Road Metro'), findsNothing);

        // Filter to Ongoing
        await tester.tap(find.byKey(const ValueKey('ride_filter_ongoing')));
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsOneWidget);
        expect(find.text('Indiranagar 100ft Road'), findsOneWidget);

        // Filter to Completed
        final completedChip = find.byKey(
          const ValueKey('ride_filter_completed'),
        );
        await tester.ensureVisible(completedChip);
        await tester.tap(completedChip);
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsOneWidget);
        expect(find.text('MG Road Metro'), findsOneWidget);

        // Filter to Cancelled -> filtered empty state with Show All Rides & Offer a Ride
        final cancelledChip = find.byKey(
          const ValueKey('ride_filter_cancelled'),
        );
        await tester.ensureVisible(cancelledChip);
        await tester.tap(cancelledChip);
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsNothing);
        expect(find.text('No Cancelled Rides'), findsOneWidget);
        expect(find.text('Show All Rides'), findsOneWidget);

        // Reset via Show All Rides
        await tester.ensureVisible(find.text('Show All Rides'));
        await tester.tap(find.text('Show All Rides'));
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsNWidgets(3));
      },
    );

    testWidgets(
      'Opens ride details bottom sheet, navigates to DriverRequestsScreen and OfferRideScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MyRidesScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Ride card renders RideModel & BookingService summary
        expect(find.text('Downtown Metro Station'), findsOneWidget);
        expect(find.text('Tech Park Campus'), findsOneWidget);
        expect(find.text('Honda City • KA-01-AB-1234'), findsOneWidget);
        expect(find.text('3 of 4 seats left'), findsOneWidget);
        expect(find.text('1 pending • 1 seat confirmed'), findsOneWidget);

        // Open Ride Details bottom sheet
        final detailsBtn = find.widgetWithText(OutlinedButton, 'View Details');
        await tester.ensureVisible(detailsBtn);
        await tester.tap(detailsBtn);
        await tester.pumpAndSettle();

        expect(find.text('Offered Ride Details'), findsOneWidget);
        expect(find.text('Passenger Requests (2)'), findsOneWidget);
        expect(find.text('Ankit Mehra'), findsOneWidget);
        expect(find.text('Meera Nair'), findsOneWidget);

        // Navigate to DriverRequestsScreen via Manage Passenger Requests
        final manageBtn = find.widgetWithText(
          ElevatedButton,
          'Manage Passenger Requests',
        );
        await tester.ensureVisible(manageBtn);
        await tester.tap(manageBtn);
        await tester.pumpAndSettle();
        expect(find.text('Incoming Ride Requests'), findsOneWidget);

        // Return to MyRidesScreen
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Navigate to OfferRideScreen via header shortcut
        await tester.tap(find.byKey(const ValueKey('header_offer_ride_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Journey Details'), findsOneWidget);
      },
    );

    testWidgets(
      'Joined Rides tab renders real bookings and supports cancelling pending request with confirmation',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MyRidesScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Joined Rides'));
        await tester.pumpAndSettle();

        expect(find.text('Koramangala, Bengaluru'), findsWidgets);
        expect(find.text('Cancel Request'), findsOneWidget);

        // Tap Cancel Request -> confirmation dialog
        await tester.ensureVisible(find.text('Cancel Request'));
        await tester.tap(find.text('Cancel Request'));
        await tester.pumpAndSettle();
        expect(find.text('Cancel Join Request'), findsOneWidget);

        // Confirm cancellation
        await tester.tap(
          find.widgetWithText(ElevatedButton, 'Cancel Request'),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Join request cancelled successfully.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Shows empty state when no rides are offered yet and Joined Rides empty state',
      (WidgetTester tester) async {
        PlaceholderRideService.instance.resetMockRides([]);
        PlaceholderBookingService.instance.resetMockBookings([]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const MyRidesScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No Rides Offered Yet'), findsOneWidget);
        expect(
          find.widgetWithText(ElevatedButton, 'Offer a Ride'),
          findsOneWidget,
        );

        await tester.tap(find.text('Joined Rides'));
        await tester.pumpAndSettle();
        expect(find.text('No Joined Rides Yet'), findsOneWidget);
        expect(
          find.widgetWithText(ElevatedButton, 'Find a Ride'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Displays loading indicator and error state with working retry',
      (WidgetTester tester) async {
        final stubService = _StubRideService();
        final completer = Completer<List<RideModel>>();
        var calls = 0;

        stubService.onGetOffered = (driverId) {
          calls++;
          if (calls == 1) return completer.future;
          return PlaceholderRideService.instance.getRidesOfferedByDriver(
            driverId,
          );
        };

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: MyRidesScreen(rideService: stubService),
          ),
        );
        await tester.pump();

        expect(find.text('Loading your rides...'), findsOneWidget);

        completer.completeError(Exception('Load failure'));
        await tester.pumpAndSettle();

        expect(find.text('Unable to Load Rides'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.byType(MyRideCard), findsOneWidget);
      },
    );

    testWidgets(
      'Renders cleanly without overflow across Light/Dark and 320, 390, 840, 1280 widths',
      (WidgetTester tester) async {
        final configs = <(String, Size, ThemeData)>[
          ('Mobile 320 Light', const Size(320, 568), AppTheme.lightTheme),
          ('Mobile 390 Dark', const Size(390, 844), AppTheme.darkTheme),
          ('Tablet 840 Light', const Size(840, 1024), AppTheme.lightTheme),
          ('Desktop 1280 Dark', const Size(1280, 800), AppTheme.darkTheme),
        ];

        for (final (label, size, theme) in configs) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(label),
              theme: theme,
              home: const MyRidesScreen(),
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow or render exception on $label',
          );
          expect(find.byType(MyRideCard), findsOneWidget);
        }
      },
    );
  });
}
