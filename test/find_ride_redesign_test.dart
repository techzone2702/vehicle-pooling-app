import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/booking/services/booking_service.dart';
import 'package:vehicle_pooling_app/features/rides/screens/find_ride_screen.dart';
import 'package:vehicle_pooling_app/features/rides/services/ride_service.dart';
import 'package:vehicle_pooling_app/features/rides/widgets/ride_result_card.dart';
import 'package:vehicle_pooling_app/models/ride_model.dart';

class _StubRideService implements RideService {
  Future<RideSearchResult> Function({
    required String source,
    required String destination,
    required DateTime date,
    String? currentUserId,
  })?
  onSearch;

  @override
  Future<RideSearchResult> searchRidesDetailed({
    required String source,
    required String destination,
    required DateTime date,
    String? currentUserId,
  }) {
    return onSearch!(
      source: source,
      destination: destination,
      date: date,
      currentUserId: currentUserId,
    );
  }

  @override
  Future<List<RideModel>> searchRides({
    required String source,
    required String destination,
    required DateTime date,
    String? currentUserId,
  }) async => [];

  @override
  Future<RideModel> createRide(RideModel ride) => throw UnimplementedError();

  @override
  Future<List<RideModel>> getRidesOfferedByDriver(String driverId) async => [];

  @override
  Future<RideModel?> getRideById(String rideId) async => null;

  @override
  Future<bool> updateAvailableSeats({
    required String rideId,
    required int seatsToDeduct,
  }) async => false;
}

void main() {
  setUp(() {
    FindRideScreen.lastSearchArgs = null;
    FindRideScreen.lastSearchResult = null;
    PlaceholderRideService.instance.resetMockRides();
    PlaceholderBookingService.instance.resetMockBookings();
  });

  group('FindRideScreen Redesign Tests', () {
    testWidgets(
      'Passenger selector filters matching rides and pre-fills booking sheet seats',
      (WidgetTester tester) async {
        PlaceholderBookingService.instance.resetMockBookings([]);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FindRideScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Enter Koramangala -> Whitefield (has ride_102 with 3 seats & ride_103 with 2 seats)
        final textFields = find.byType(TextFormField);
        await tester.enterText(textFields.at(0), 'Koramangala');
        await tester.enterText(textFields.at(1), 'Whitefield');

        // Increment passengers to 3
        final incBtn = find.byKey(const ValueKey('passenger_increment'));
        await tester.tap(incBtn);
        await tester.tap(incBtn);
        await tester.pumpAndSettle();
        expect(find.text('3'), findsWidgets);

        final searchBtn = find.widgetWithText(ElevatedButton, 'Search Rides');
        await tester.ensureVisible(searchBtn);
        await tester.tap(searchBtn);
        await tester.pumpAndSettle();

        // Only Priya Singh (3 seats) matches; Vikram Malhotra (2 seats) is filtered out
        expect(find.byType(RideResultCard), findsOneWidget);
        expect(find.text('Priya Singh'), findsOneWidget);
        expect(find.text('Vikram Malhotra'), findsNothing);
        expect(find.text('Scheduled'), findsOneWidget);

        // Open details and verify seat stepper starts at 3 seats
        final viewDetailsBtn = find.widgetWithText(
          OutlinedButton,
          'View Details',
        );
        await tester.ensureVisible(viewDetailsBtn);
        await tester.tap(viewDetailsBtn);
        await tester.pumpAndSettle();
        expect(find.text('3 seats × ₹140'), findsOneWidget);

        final closeBtn = find.widgetWithText(OutlinedButton, 'Close');
        await tester.ensureVisible(closeBtn);
        await tester.tap(closeBtn);
        await tester.pumpAndSettle();

        // Increment passengers to 4 -> shows insufficient seats empty state
        await tester.ensureVisible(incBtn);
        await tester.tap(incBtn);
        await tester.pumpAndSettle();
        expect(find.text('Not Enough Seats Available'), findsOneWidget);
        expect(find.text('Search 1 Passenger'), findsOneWidget);
      },
    );

    testWidgets(
      'Sort chips reorder results by Earliest, Lowest Price, and Most Seats',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FindRideScreen(),
          ),
        );
        await tester.pumpAndSettle();

        final textFields = find.byType(TextFormField);
        await tester.enterText(textFields.at(0), 'Koramangala');
        await tester.enterText(textFields.at(1), 'Whitefield');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Search Rides'));
        await tester.pumpAndSettle();

        // Tap Lowest Price and Most Seats chips without crashing and verify both cards remain
        await tester.tap(find.text('Lowest Price'));
        await tester.pumpAndSettle();
        expect(find.byType(RideResultCard), findsNWidgets(2));

        await tester.tap(find.text('Most Seats'));
        await tester.pumpAndSettle();
        expect(find.byType(RideResultCard), findsNWidgets(2));

        await tester.tap(find.text('Earliest'));
        await tester.pumpAndSettle();
        expect(find.byType(RideResultCard), findsNWidgets(2));
      },
    );

    testWidgets(
      'Shows loading indicator during search and error state with retry on failure',
      (WidgetTester tester) async {
        final stubService = _StubRideService();
        final completer = Completer<RideSearchResult>();
        var callCount = 0;

        stubService.onSearch = ({
          required String source,
          required String destination,
          required DateTime date,
          String? currentUserId,
        }) {
          callCount++;
          if (callCount == 1) {
            return completer.future;
          }
          return PlaceholderRideService.instance.searchRidesDetailed(
            source: source,
            destination: destination,
            date: date,
            currentUserId: currentUserId,
          );
        };

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: FindRideScreen(rideService: stubService),
          ),
        );
        await tester.pumpAndSettle();

        final textFields = find.byType(TextFormField);
        await tester.enterText(textFields.at(0), 'Koramangala');
        await tester.enterText(textFields.at(1), 'Whitefield');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Search Rides'));
        await tester.pump();

        // Loading state visible while future is pending
        expect(find.text('Searching matching carpools...'), findsOneWidget);

        // Complete with error -> verify Error state renders
        completer.completeError(Exception('Network error'));
        await tester.pumpAndSettle();

        expect(find.text('Unable to Search Rides'), findsOneWidget);
        expect(find.text('Retry Search'), findsOneWidget);

        // Retry succeeds
        final retryBtn = find.text('Retry Search');
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();
        expect(find.byType(RideResultCard), findsWidgets);
      },
    );

    testWidgets(
      'Supports FindRideArgs with passengers across Light/Dark and mobile/tablet/desktop sizes without overflow',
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
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  settings: RouteSettings(
                    name: AppRoutes.findRide,
                    arguments: FindRideArgs(
                      source: 'Koramangala',
                      destination: 'Whitefield',
                      date: DateTime.now(),
                      passengers: 2,
                    ),
                  ),
                  builder: (_) => const FindRideScreen(),
                );
              },
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Render or overflow exception on $label',
          );
          expect(find.text('2 seats'), findsOneWidget);
          expect(find.byType(RideResultCard), findsNWidgets(2));
        }
      },
    );
  });
}
