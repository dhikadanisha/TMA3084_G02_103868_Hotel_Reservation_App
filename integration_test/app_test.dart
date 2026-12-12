import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/firebase_options.dart';
import 'package:hotel_reservation_app/map_screen.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/signup_page.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await dotenv.load(fileName: '.env');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  testWidgets(
      'End-to-end navigation from SignUp to RoomList and Nearby Hotels Map',
      (WidgetTester tester) async {
    // 1. Verify SignUp / Login screen renders
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const SignUpPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign up'), findsOneWidget);

    // 2. Verify BookingFormPage renders
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const BookingFormPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Book your stay'), findsOneWidget);

    // 3. Open RoomListPage and tap the Map icon to open HotelMapScreen
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const RoomListPage(
          location: 'Kota Samarahan',
          checkIn: '2026-12-12',
          checkOut: '2026-12-14',
          roomCount: 1,
          adultCount: 2,
          childCount: 0,
          minPrice: 50,
          maxPrice: 500,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Room'), findsOneWidget);

    await tester.tap(find.byTooltip('View Map'));
    await tester.pumpAndSettle();

    // 4. Verify HotelMapScreen renders with map controls
    expect(find.byType(HotelMapScreen), findsOneWidget);
    expect(find.text('Nearby Hotels Map'), findsOneWidget);
    expect(find.text('Locate me'), findsOneWidget);
  });
}
