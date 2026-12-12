import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

// Tall test screen so every widget is visible without scrolling.
Future<void> pumpForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

// Opens a date picker and accepts the date it suggests.
Future<void> pickDate(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

// Finds a message inside the error pop-up only.
Finder inPopup(String message) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(message));

Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(field('Location'), 'Kuching');
  await pickDate(tester, const Key('checkInButton'));
  await pickDate(tester, const Key('checkOutButton'));
  await tester.enterText(field('Name'), 'Ali Hassan');
  await tester.enterText(field('Phone number'), '0123456789');
  await tester.enterText(field('Age'), '25');
  await tester.enterText(field('Email'), 'ali@gmail.com');
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

void main() {
  testWidgets('AC1: empty form shows a pop-up listing every missing field', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    const messages = [
      'Please enter a location',
      'Choose a check-in date',
      'Choose a check-out date',
      'Please enter your name',
      'Please enter your phone number',
      'Please enter your age',
      'Please enter your gmail',
      'Please accept the hotel policy',
    ];

    expect(find.text('Please fix the following'), findsOneWidget);
    for (final message in messages) {
      expect(find.text(message), findsOneWidget);
    }

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // The messages are only in the pop-up, not under the fields.
    expect(find.byType(AlertDialog), findsNothing);
    for (final message in messages) {
      expect(find.text(message), findsNothing);
    }
  });

  testWidgets('AC2: phone number with fewer than 10 digits is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Phone number'), '12345');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(inPopup('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3: name shorter than 3 characters is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Name'), 'Al');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(inPopup('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4: valid booking opens the Choose Your Room screen', (
    tester,
  ) async {
    await pumpForm(tester);

    await fillValidForm(tester);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Please fix the following'), findsNothing);
    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(find.text('Booking saved for Ali Hassan'), findsOneWidget);
  });

  testWidgets('AC5: fixing the name removes it from the pop-up', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(inPopup('Please enter your name'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Name'), 'Ali Hassan');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Please fix the following'), findsOneWidget);
    expect(find.text('Please enter your name'), findsNothing);
    expect(inPopup('Please enter your phone number'), findsOneWidget);
  });

  testWidgets('AC6: choosing only a check-in date still asks for check-out', (
    tester,
  ) async {
    await pumpForm(tester);

    await pickDate(tester, const Key('checkInButton'));
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a check-in date'), findsNothing);
    expect(inPopup('Choose a check-out date'), findsOneWidget);
  });

  testWidgets('AC7: the guests sheet updates rooms, adults and children', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(find.text('1 room, 2 adults, 0 children'), findsOneWidget);

    await tester.tap(find.byKey(const Key('guestsButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adults_add')));
    await tester.tap(find.byKey(const Key('children_add')));
    await tester.pump();

    expect(find.text('1 room, 3 adults, 1 child'), findsOneWidget);
  });

  testWidgets('AC8: the price range starts at RM0 - RM470', (tester) async {
    await pumpForm(tester);

    expect(find.text('RM0 - RM470'), findsOneWidget);
    expect(find.byType(RangeSlider), findsOneWidget);
  });

  testWidgets('AC9: an age under 18 shows the age message', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Age'), '16');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(inPopup('Age must be above 18'), findsOneWidget);
  });

  testWidgets('AC10: an email that is not Gmail shows the format message', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Email'), 'ali@mail.com');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(inPopup('Please enter the correct format of gmail'), findsOneWidget);
  });
}
