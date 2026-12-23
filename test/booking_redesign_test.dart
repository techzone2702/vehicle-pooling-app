import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/booking/screens/booking_screen.dart';
import 'package:vehicle_pooling_app/features/booking/services/booking_service.dart';
import 'package:vehicle_pooling_app/features/booking/widgets/booking_card.dart';
import 'package:vehicle_pooling_app/features/rides/services/ride_service.dart';
import 'package:vehicle_pooling_app/models/booking_model.dart';

class _StubBookingService implements BookingService {
  Future<List<BookingModel>> Function(String userId)? onGetBookings;

  @override
  Future<List<BookingModel>> getBookingsForUser(String userId) =>
      onGetBookings!(userId);

  @override
  Future<BookingModel> acceptBookingRequest(String bookingId) =>
      throw UnimplementedError();

  @override
  Future<BookingModel> createBookingRequest({
    required String rideId,
    required String passengerId,
    required int seats,
    required double totalPrice,
    String? passengerName,
    String? passengerPhone,
    String? source,
    String? destination,
    DateTime? departureTime,
  }) => throw UnimplementedError();

  @override
  Future<List<BookingModel>> getIncomingRequestsForDriver(
    String driverId,
  ) async => [];

  @override
  Future<List<BookingModel>> getRequestsForRide(String rideId) async => [];

  @override
  Future<bool> hasPendingRequestForRide({
    required String rideId,
    required String passengerId,
  }) async => false;

  @override
  Future<BookingModel> rejectBookingRequest(String bookingId) =>
      throw UnimplementedError();

  @override
  Future<BookingModel> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
  }) => throw UnimplementedError();
}

void main() {
  setUp(() {
    PlaceholderRideService.instance.resetMockRides();
    PlaceholderBookingService.instance.resetMockBookings();
  });

  group('BookingScreen Redesign Tests', () {
    testWidgets(
      'Renders header, status filter chips with counts, enriched RideModel info, and filters bookings accurately',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookingScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Header & Subtitle
        expect(find.text('My Bookings'), findsOneWidget);
        expect(
          find.text('Track and manage your ride bookings'),
          findsOneWidget,
        );

        // Filter chip counts match actual default bookings for u_1
        expect(find.text('All (3)'), findsOneWidget);
        expect(find.text('Pending (1)'), findsOneWidget);
        expect(find.text('Accepted (1)'), findsOneWidget);
        expect(find.text('Rejected (1)'), findsOneWidget);
        expect(find.text('Cancelled (0)'), findsOneWidget);
        expect(find.byType(BookingCard), findsNWidgets(3));

        // Enriched driver & vehicle details from RideService.getRideById
        expect(find.text('Priya Singh'), findsWidgets);
        expect(find.text('Hyundai Creta • KA-05-MN-9876'), findsWidgets);
        expect(find.text('Ananya Roy'), findsOneWidget);

        // Filter to Pending
        await tester.tap(find.byKey(const ValueKey('booking_filter_pending')));
        await tester.pumpAndSettle();
        expect(find.byType(BookingCard), findsOneWidget);
        expect(find.text('Booking #BOOK_P1'), findsOneWidget);

        // Filter to Accepted (no Cancel Request button on accepted booking)
        await tester.tap(find.byKey(const ValueKey('booking_filter_accepted')));
        await tester.pumpAndSettle();
        expect(find.byType(BookingCard), findsOneWidget);
        expect(find.text('Booking #BOOK_P2'), findsOneWidget);
        expect(find.text('Cancel Request'), findsNothing);

        // Filter to Cancelled -> filtered empty state with Show All Bookings & Find a Ride
        final cancelledChip = find.byKey(
          const ValueKey('booking_filter_cancelled'),
        );
        await tester.ensureVisible(cancelledChip);
        await tester.tap(cancelledChip);
        await tester.pumpAndSettle();
        expect(find.byType(BookingCard), findsNothing);
        expect(find.text('No Cancelled Bookings'), findsOneWidget);
        expect(find.text('Show All Bookings'), findsOneWidget);

        // Reset via Show All Bookings
        await tester.ensureVisible(find.text('Show All Bookings'));
        await tester.tap(find.text('Show All Bookings'));
        await tester.pumpAndSettle();
        expect(find.byType(BookingCard), findsNWidgets(3));
      },
    );

    testWidgets(
      'Opens Booking Details bottom sheet with complete ride/driver info and supports pending cancellation with confirmation',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookingScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Filter to Pending so we open BOOK_P1 details deterministically
        await tester.tap(find.byKey(const ValueKey('booking_filter_pending')));
        await tester.pumpAndSettle();

        final viewDetailsBtn = find.widgetWithText(
          OutlinedButton,
          'View Details',
        );
        await tester.ensureVisible(viewDetailsBtn);
        await tester.tap(viewDetailsBtn);
        await tester.pumpAndSettle();

        expect(find.text('Booking Details'), findsOneWidget);
        expect(find.text('Driver Details'), findsOneWidget);
        expect(find.text('Vehicle Specifications'), findsOneWidget);
        expect(find.text('Driver Instructions'), findsOneWidget);
        expect(find.text('Booking Timeline'), findsOneWidget);

        // Cancel from inside Booking Details sheet -> triggers confirmation dialog
        final cancelInSheet = find.widgetWithText(
          ElevatedButton,
          'Cancel Request',
        );
        await tester.ensureVisible(cancelInSheet);
        await tester.tap(cancelInSheet);
        await tester.pumpAndSettle();

        expect(find.text('Cancel Join Request'), findsOneWidget);

        // Dismiss first with Keep Request
        await tester.tap(find.text('Keep Request'));
        await tester.pumpAndSettle();
        expect(find.text('Pending (1)'), findsOneWidget);

        // Cancel from card and confirm
        final cardCancelBtn = find.widgetWithText(
          OutlinedButton,
          'Cancel Request',
        );
        await tester.ensureVisible(cardCancelBtn);
        await tester.tap(cardCancelBtn);
        await tester.pumpAndSettle();

        await tester.tap(
          find.widgetWithText(ElevatedButton, 'Cancel Request'),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Join request cancelled successfully.'),
          findsOneWidget,
        );
        expect(find.text('Pending (0)'), findsOneWidget);
        expect(find.text('Cancelled (1)'), findsOneWidget);
      },
    );

    testWidgets(
      'Shows No Bookings Yet empty state and navigates to FindRideScreen',
      (WidgetTester tester) async {
        PlaceholderBookingService.instance.resetMockBookings([]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const BookingScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No Bookings Yet'), findsOneWidget);
        final findRideBtn = find.widgetWithText(ElevatedButton, 'Find a Ride');
        expect(findRideBtn, findsOneWidget);

        await tester.ensureVisible(findRideBtn);
        await tester.tap(findRideBtn);
        await tester.pumpAndSettle();
        expect(find.text('Search Available Rides'), findsOneWidget);
      },
    );

    testWidgets(
      'Displays loading indicator during retrieval and error state with working retry',
      (WidgetTester tester) async {
        final stubBooking = _StubBookingService();
        final completer = Completer<List<BookingModel>>();
        var calls = 0;

        stubBooking.onGetBookings = (userId) {
          calls++;
          if (calls == 1) return completer.future;
          return PlaceholderBookingService.instance.getBookingsForUser(userId);
        };

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: BookingScreen(bookingService: stubBooking),
          ),
        );
        await tester.pump();

        expect(find.text('Loading your bookings...'), findsOneWidget);

        completer.completeError(Exception('Network failure'));
        await tester.pumpAndSettle();

        expect(find.text('Unable to Load Bookings'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.byType(BookingCard), findsNWidgets(3));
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
              home: const BookingScreen(),
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow or render exception on $label',
          );
          expect(find.byType(BookingCard), findsNWidgets(3));
        }
      },
    );
  });
}
