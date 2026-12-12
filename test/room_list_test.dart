import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRooms(
  WidgetTester tester, {
  int minPrice = kMinRoomPrice,
  int maxPrice = kMaxRoomPrice,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: RoomListPage(
        location: 'Kuching',
        checkIn: '27/11/2026',
        checkOut: '29/11/2026',
        roomCount: 1,
        adultCount: 2,
        childCount: 0,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    ),
  );
}

List<ExpansionPanel> panels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

List<String> names(
  SortOption sortBy, {
  int minPrice = kMinRoomPrice,
  int maxPrice = kMaxRoomPrice,
}) {
  return buildRooms(
    minPrice: minPrice,
    maxPrice: maxPrice,
    sortBy: sortBy,
  ).map((r) => r.name).toList();
}

void main() {
  group('RoomListPage', () {
    testWidgets('shows the trip summary', (tester) async {
      await pumpRooms(tester);

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(find.text('Kuching'), findsOneWidget);
      expect(find.text('27/11/2026 - 29/11/2026'), findsOneWidget);
      expect(find.text('1 room, 2 adults, 0 children'), findsOneWidget);
    });

    testWidgets('the first result starts open and the others closed', (
      tester,
    ) async {
      await pumpRooms(tester);

      expect(panels(tester).map((p) => p.isExpanded), [
        true,
        false,
        false,
        false,
        false,
        false,
      ]);
    });

    testWidgets('tapping a collapsed header opens that panel', (tester) async {
      await pumpRooms(tester);

      await tester.tap(find.text('Double Room'));
      await tester.pumpAndSettle();

      expect(panels(tester).map((p) => p.isExpanded), [
        true,
        true,
        false,
        false,
        false,
        false,
      ]);
    });

    testWidgets('tapping an open header closes it', (tester) async {
      await pumpRooms(tester);

      await tester.tap(find.text('Single Room'));
      await tester.pumpAndSettle();

      expect(panels(tester).first.isExpanded, isFalse);
    });

    testWidgets('only rooms inside the price range are listed', (tester) async {
      await pumpRooms(tester, minPrice: 200, maxPrice: 300);

      expect(panels(tester).length, 2);
      expect(find.text('King Room'), findsOneWidget);
      expect(find.text('Family Room'), findsOneWidget);
      expect(find.text('Single Room'), findsNothing);
    });

    testWidgets('Reserve asks to confirm, then shows a message', (
      tester,
    ) async {
      await pumpRooms(tester);

      await tester.tap(find.byKey(const Key('reserve_1')));
      await tester.pumpAndSettle();
      expect(find.text('Confirm reservation'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Single Room reserved'), findsOneWidget);
    });

    testWidgets('cancelling the confirmation reserves nothing', (tester) async {
      await pumpRooms(tester);

      await tester.tap(find.byKey(const Key('reserve_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Single Room reserved'), findsNothing);
    });

    testWidgets('tapping a sort option re-orders the rooms', (tester) async {
      await pumpRooms(tester);

      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Single Room'), lessThan(top('Royal Suite')));

      await tester.tap(find.byKey(const Key('sort_highestPrice')));
      await tester.pumpAndSettle();

      expect(top('Royal Suite'), lessThan(top('Single Room')));
    });

    testWidgets('sorting again opens the new first result', (tester) async {
      await pumpRooms(tester);

      await tester.tap(find.byKey(const Key('sort_highestPrice')));
      await tester.pumpAndSettle();

      expect(panels(tester).map((p) => p.isExpanded), [
        true,
        false,
        false,
        false,
        false,
        false,
      ]);
    });

    testWidgets('sorting keeps the price filter', (tester) async {
      await pumpRooms(tester, minPrice: 200, maxPrice: 300);

      await tester.tap(find.byKey(const Key('sort_lowestPrice')));
      await tester.pumpAndSettle();

      expect(panels(tester).length, 2);
      expect(find.text('Single Room'), findsNothing);
    });

    testWidgets('shows a message when no room matches', (tester) async {
      await pumpRooms(tester, minPrice: 130, maxPrice: 170);

      expect(find.text('No rooms match your price range'), findsOneWidget);
      expect(find.byType(ExpansionPanelList), findsNothing);
    });
  });

  group('buildRooms sorting', () {
    test('best match keeps the catalog order', () {
      expect(names(SortOption.bestMatch), [
        'Single Room',
        'Double Room',
        'King Room',
        'Family Room',
        'Deluxe Suite',
        'Royal Suite',
      ]);
    });

    test('stars sorts 5 to 0, cheaper first on a tie', () {
      expect(names(SortOption.stars), [
        'Deluxe Suite',
        'Royal Suite',
        'King Room',
        'Family Room',
        'Single Room',
        'Double Room',
      ]);
    });

    test('lowest price sorts from cheapest', () {
      expect(names(SortOption.lowestPrice).first, 'Single Room');
      expect(names(SortOption.lowestPrice).last, 'Royal Suite');
    });

    test('highest price sorts from most expensive', () {
      expect(names(SortOption.highestPrice).first, 'Royal Suite');
      expect(names(SortOption.highestPrice).last, 'Single Room');
    });

    test('limited time offer puts the offers first', () {
      expect(names(SortOption.limitedOffer).take(2), [
        'King Room',
        'Royal Suite',
      ]);
    });

    test('top rated sorts by guest rating', () {
      expect(names(SortOption.topRated).first, 'Royal Suite');
      expect(names(SortOption.topRated).last, 'Single Room');
    });
  });

  group('helpers', () {
    test('guestSummary uses singular and plural words', () {
      expect(guestSummary(1, 1, 1), '1 room, 1 adult, 1 child');
      expect(guestSummary(2, 3, 0), '2 rooms, 3 adults, 0 children');
    });

    test('every sort option has a label', () {
      expect(SortOption.values.map((o) => o.label), [
        'Best match',
        'Stars (5 to 0)',
        'Lowest price',
        'Highest price',
        'Limited time offer',
        'Top rated by all guests',
      ]);
    });
  });
}
