import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_pooling_app/core/theme/app_theme.dart';
import 'package:vehicle_pooling_app/core/utils/app_routes.dart';
import 'package:vehicle_pooling_app/features/booking/services/booking_service.dart';
import 'package:vehicle_pooling_app/features/home/screens/home_screen.dart';
import 'package:vehicle_pooling_app/features/rides/services/ride_service.dart';

void main() {
  setUp(() {
    PlaceholderRideService.instance.resetMockRides();
    PlaceholderBookingService.instance.resetMockBookings();
  });

  group('Home Screen Redesign Functional & UI Tests', () {
    testWidgets(
      'Find a Ride and Offer a Ride action cards navigate to their respective screens',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        // Tap 'Find a Ride' primary CTA button
        final findRideBtn = find.widgetWithText(ElevatedButton, 'Find a Ride');
        await tester.ensureVisible(findRideBtn);
        await tester.tap(findRideBtn);
        await tester.pumpAndSettle();
        expect(find.text('Search Available Rides'), findsOneWidget);

        // Return to Home
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Where would you like to go?'), findsOneWidget);

        // Tap 'Offer a Ride' secondary CTA button
        final offerRideBtn = find.widgetWithText(
          OutlinedButton,
          'Offer a Ride',
        );
        await tester.ensureVisible(offerRideBtn);
        await tester.tap(offerRideBtn);
        await tester.pumpAndSettle();
        expect(find.text('Journey Details'), findsOneWidget);
      },
    );

    testWidgets(
      'Available Routes chip populates Quick Ride Search and launches FindRideScreen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Available Routes'), findsOneWidget);
        final routeChip = find.widgetWithText(
          ActionChip,
          'Koramangala → Whitefield Tech Park',
        );
        expect(routeChip, findsOneWidget);

        await tester.ensureVisible(routeChip);
        await tester.tap(routeChip);
        await tester.pumpAndSettle();

        // Verify inputs populated from real ride route
        expect(find.text('Koramangala, Bengaluru'), findsWidgets);
        expect(find.text('Whitefield Tech Park'), findsWidgets);

        final searchBtn = find.widgetWithText(ElevatedButton, 'Search Rides');
        await tester.ensureVisible(searchBtn);
        await tester.tap(searchBtn);
        await tester.pumpAndSettle();

        // FindRideScreen auto-executes the search and renders matching rides
        expect(find.text('Search Available Rides'), findsOneWidget);
        expect(find.text('Priya Singh'), findsWidgets);
      },
    );

    testWidgets(
      'Displays polished empty states when no upcoming rides or bookings exist',
      (WidgetTester tester) async {
        PlaceholderRideService.instance.resetMockRides([]);
        PlaceholderBookingService.instance.resetMockBookings([]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const HomeScreen(),
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No upcoming rides yet'), findsOneWidget);
        expect(find.text('No recent bookings'), findsOneWidget);
        expect(find.text('Browse Rides'), findsOneWidget);
        expect(find.text('Available Routes'), findsNothing);
      },
    );

    testWidgets(
      'Renders Home Screen cleanly in Light and Dark modes across mobile, tablet, and desktop widths',
      (WidgetTester tester) async {
        final configs = <(String, Size, ThemeData)>[
          ('Mobile Light', const Size(320, 568), AppTheme.lightTheme),
          ('Mobile Dark', const Size(390, 844), AppTheme.darkTheme),
          ('Tablet Light', const Size(840, 1024), AppTheme.lightTheme),
          ('Desktop Dark', const Size(1280, 800), AppTheme.darkTheme),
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
              home: const HomeScreen(),
              onGenerateRoute: AppRoutes.onGenerateRoute,
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow or render exception on $label',
          );
          expect(find.text('Where would you like to go?'), findsOneWidget);
          expect(find.text('Upcoming Rides'), findsOneWidget);
          expect(find.text('Recent Bookings'), findsOneWidget);
        }
      },
    );
  });
}
