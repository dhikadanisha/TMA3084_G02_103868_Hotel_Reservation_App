// REQ-112: a guest can search for and reserve a room only after entering
// valid details. One widget test per acceptance criterion (AC1-AC5).
//
// >>> ADAPT THE "ASSUMPTIONS" BLOCK BELOW TO YOUR REAL WIDGET <<<
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// TODO: replace `your_app` with the name in pubspec.yaml.
import 'package:hotel_reservation_app/booking_form_page.dart';

// ---------------------------------------------------------------------------
// ASSUMPTIONS (change to match BookingFormPage)
// ---------------------------------------------------------------------------
const kLocation = Key('locationField'); // TextFormField
const kCheckIn = Key('checkInField'); // tap opens showDatePicker
const kCheckOut = Key('checkOutField'); // tap opens showDatePicker
const kName = Key('nameField');
const kPhone = Key('phoneField');
const kAge = Key('ageField');
const kGmail = Key('gmailField');
const kPolicy = Key('policyCheckbox'); // Checkbox / CheckboxListTile
const kSearch = Key('searchButton');

const kDialogCloseLabel = 'OK'; // button that closes the error pop-up
const kNextScreenTitle = 'Choose Your Room';
const kNameMissingMsg = 'Please enter your name';
const kPhoneMsg = 'Use 10 or 11 digits, numbers only';
const kNameShortMsg = 'Name must have at least 3 characters';
// ---------------------------------------------------------------------------

Future<void> pumpForm(WidgetTester tester) async {
  // Tall viewport so every field is on screen without scrolling.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: BookingFormPage()));
  await tester.pumpAndSettle();
}

/// Opens the date picker on [field] and picks [date] (must be in the current
/// or next month relative to today), then confirms.
Future<void> pickDate(WidgetTester tester, Key field, DateTime date) async {
  await tester.tap(find.byKey(field));
  await tester.pumpAndSettle();

  final now = DateTime.now();
  if (date.month != now.month) {
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('${date.day}').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Fills the whole form with valid data; individual fields can be overridden
/// or skipped (pass null to leave a text field empty).
Future<void> fillForm(
  WidgetTester tester, {
  String? name = 'Alice',
  String? phone = '0123456789',
}) async {
  final today = DateTime.now();
  final tomorrow = today.add(const Duration(days: 1));

  await tester.enterText(find.byKey(kLocation), 'Kuching');
  await pickDate(tester, kCheckIn, today);
  await pickDate(tester, kCheckOut, tomorrow);
  if (name != null) await tester.enterText(find.byKey(kName), name);
  if (phone != null) await tester.enterText(find.byKey(kPhone), phone);
  await tester.enterText(find.byKey(kAge), '25');
  await tester.enterText(find.byKey(kGmail), 'alice@gmail.com');
  await tester.tap(find.byKey(kPolicy));
  await tester.pumpAndSettle();
}

Future<void> tapSearch(WidgetTester tester) async {
  await tester.tap(find.byKey(kSearch));
  await tester.pumpAndSettle();
}

/// True if some Text inside the open dialog mentions [keyword]
/// (case-insensitive), so it works for one combined message or one per line.
Finder dialogMentions(String keyword) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byWidgetPredicate((w) =>
          w is Text &&
          (w.data ?? w.textSpan?.toPlainText() ?? '')
              .toLowerCase()
              .contains(keyword.toLowerCase())),
    );

void main() {
  testWidgets(
      'AC1: tapping Search with every field empty shows a pop-up listing all errors',
      (tester) async {
    await pumpForm(tester);

    await tapSearch(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    for (final keyword in [
      'location',
      'check-in',
      'check-out',
      'name',
      'phone',
      'age',
      'gmail',
      'policy',
    ]) {
      expect(dialogMentions(keyword), findsWidgets,
          reason: 'pop-up should list an error for "$keyword"');
    }
  });

  testWidgets(
      'AC2: phone with fewer than 10 digits shows "Use 10 or 11 digits, numbers only"',
      (tester) async {
    await pumpForm(tester);
    await fillForm(tester, phone: '12345');

    await tapSearch(tester);

    expect(find.textContaining(kPhoneMsg), findsWidgets);
    expect(find.text(kNextScreenTitle), findsNothing);
  });

  testWidgets(
      'AC3: name with fewer than 3 characters shows "Name must have at least 3 characters"',
      (tester) async {
    await pumpForm(tester);
    await fillForm(tester, name: 'Al');

    await tapSearch(tester);

    expect(find.textContaining(kNameShortMsg), findsWidgets);
    expect(find.text(kNextScreenTitle), findsNothing);
  });

  testWidgets('AC4: all details valid and policy accepted opens Choose Your Room',
      (tester) async {
    await pumpForm(tester);
    await fillForm(tester);

    await tapSearch(tester);

    expect(find.text(kNextScreenTitle), findsOneWidget);
    expect(find.byType(BookingFormPage), findsNothing);
  });

  testWidgets(
      'AC5: after closing the pop-up and entering a valid name, "Please enter your name" disappears',
      (tester) async {
    await pumpForm(tester);
    await fillForm(tester, name: null); // everything valid except name

    await tapSearch(tester);
    expect(find.textContaining(kNameMissingMsg), findsWidgets);

    await tester.tap(find.text(kDialogCloseLabel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(kName), 'Alice');
    await tapSearch(tester);

    expect(find.textContaining(kNameMissingMsg), findsNothing);
  });
}