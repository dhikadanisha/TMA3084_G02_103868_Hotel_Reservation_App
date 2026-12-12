// REQ-112: a guest can search for and reserve a room only after entering
// valid details. One widget test per acceptance criterion (AC1-AC5).
//
// AI draft fixed by hand to match the real BookingFormPage.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

// ---------------------------------------------------------------------------
// Keys and messages used by BookingFormPage
// ---------------------------------------------------------------------------
const kLocation = Key('locationField');
const kCheckIn = Key('checkInButton'); // tap opens showDatePicker
const kCheckOut = Key('checkOutButton'); // tap opens showDatePicker
const kName = Key('nameField');
const kPhone = Key('phoneField');
const kAge = Key('ageField');
const kGmail = Key('emailField');
const kSearch = Key('searchButton');

const kDialogCloseLabel = 'OK'; // button that closes the error pop-up
const kPopupTitle = 'Please fix the following';
const kNextScreenTitle = 'Choose Your Room';
const kNameMissingMsg = 'Please enter your name';
const kPhoneMsg = 'Use 10 or 11 digits, numbers only';
const kNameShortMsg = 'Name must have at least 3 characters';

// Every message AC1 expects in the pop-up when the form is empty.
const kEmptyFormMessages = [
  'Please enter a location',
  'Choose a check-in date',
  'Choose a check-out date',
  'Please enter your name',
  'Please enter your phone number',
  'Please enter your age',
  'Please enter your gmail',
  'Please accept the hotel policy',
];
// ---------------------------------------------------------------------------

Future<void> pumpForm(WidgetTester tester) async {
  // Tall viewport so every field is on screen without scrolling.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
  await tester.pumpAndSettle();
}

/// Opens the date picker on [field] and accepts the date it suggests.
/// (Check-in suggests today, check-out suggests the day after check-in.)
Future<void> pickDate(WidgetTester tester, Key field) async {
  await tester.tap(find.byKey(field));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Fills the whole form with valid data; the name and phone can be
/// overridden, or skipped by passing null to leave that field empty.
Future<void> fillForm(
  WidgetTester tester, {
  String? name = 'Alice',
  String? phone = '0123456789',
}) async {
  await tester.enterText(find.byKey(kLocation), 'Kuching');
  await pickDate(tester, kCheckIn);
  await pickDate(tester, kCheckOut);
  if (name != null) await tester.enterText(find.byKey(kName), name);
  if (phone != null) await tester.enterText(find.byKey(kPhone), phone);
  await tester.enterText(find.byKey(kAge), '25');
  await tester.enterText(find.byKey(kGmail), 'alice@gmail.com');
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pumpAndSettle();
}

Future<void> tapSearch(WidgetTester tester) async {
  await tester.tap(find.byKey(kSearch));
  await tester.pumpAndSettle();
}

/// Finds [message] inside the open error pop-up only.
Finder inPopup(String message) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(message));

void main() {
  testWidgets(
    'AC1: tapping Search with every field empty shows a pop-up listing all errors',
    (tester) async {
      await pumpForm(tester);

      await tapSearch(tester);

      expect(find.text(kPopupTitle), findsOneWidget);
      for (final message in kEmptyFormMessages) {
        expect(
          inPopup(message),
          findsOneWidget,
          reason: 'pop-up should list "$message"',
        );
      }
    },
  );

  testWidgets(
    'AC2: phone with fewer than 10 digits shows "Use 10 or 11 digits, numbers only"',
    (tester) async {
      await pumpForm(tester);
      await fillForm(tester, phone: '12345');

      await tapSearch(tester);

      expect(inPopup(kPhoneMsg), findsOneWidget);
      expect(find.text(kNextScreenTitle), findsNothing);
    },
  );

  testWidgets(
    'AC3: name with fewer than 3 characters shows "Name must have at least 3 characters"',
    (tester) async {
      await pumpForm(tester);
      await fillForm(tester, name: 'Al');

      await tapSearch(tester);

      expect(inPopup(kNameShortMsg), findsOneWidget);
      expect(find.text(kNextScreenTitle), findsNothing);
    },
  );

  testWidgets(
    'AC4: all details valid and policy accepted opens Choose Your Room',
    (tester) async {
      await pumpForm(tester);
      await fillForm(tester);

      await tapSearch(tester);

      expect(find.text(kNextScreenTitle), findsOneWidget);
      expect(find.text(kPopupTitle), findsNothing);
    },
  );

  testWidgets(
    'AC5: after closing the pop-up and entering a valid name, "Please enter your name" disappears',
    (tester) async {
      await pumpForm(tester);
      await fillForm(tester, name: null); // everything valid except name

      await tapSearch(tester);
      expect(inPopup(kNameMissingMsg), findsOneWidget);

      await tester.tap(find.text(kDialogCloseLabel));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(kName), 'Alice');
      await tapSearch(tester);

      expect(find.text(kNameMissingMsg), findsNothing);
      expect(find.text(kPopupTitle), findsNothing);
    },
  );
}
