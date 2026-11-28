import 'package:flutter/material.dart';

const int kMinRoomPrice = 0;
const int kMaxRoomPrice = 470;

/// The six "Sort by" choices from the Book your stay sketch.
enum SortOption {
  bestMatch,
  stars,
  lowestPrice,
  highestPrice,
  limitedOffer,
  topRated,
}

extension SortOptionLabel on SortOption {
  String get label => switch (this) {
        SortOption.bestMatch => 'Best match',
        SortOption.stars => 'Stars (5 to 0)',
        SortOption.lowestPrice => 'Lowest price',
        SortOption.highestPrice => 'Highest price',
        SortOption.limitedOffer => 'Limited time offer',
        SortOption.topRated => 'Top rated by all guests',
      };
}

class RoomType {
  RoomType({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.price,
    required this.stars,
    required this.rating,
    this.limitedOffer = false,
    this.isExpanded = false,
  });

  final int id;
  final String name;
  final IconData icon;
  final String description;
  final int price; // RM per night
  final int stars; // 0 to 5
  final double rating; // guest rating out of 10
  final bool limitedOffer;
  bool isExpanded;
}

// A fresh list each time, because isExpanded is mutable.
List<RoomType> _catalog() => [
      RoomType(
        id: 1,
        name: 'Single Room',
        icon: Icons.single_bed,
        description: 'One guest, one single bed, garden view. RM 120 per night.',
        price: 120,
        stars: 3,
        rating: 8.1,
      ),
      RoomType(
        id: 2,
        name: 'Double Room',
        icon: Icons.bed,
        description: 'Two guests, one double bed, city view. RM 180 per night.',
        price: 180,
        stars: 3,
        rating: 8.4,
      ),
      RoomType(
        id: 3,
        name: 'King Room',
        icon: Icons.king_bed,
        description: 'Two guests, one king bed, sea view. RM 240 per night.',
        price: 240,
        stars: 4,
        rating: 8.9,
        limitedOffer: true,
      ),
      RoomType(
        id: 4,
        name: 'Family Room',
        icon: Icons.family_restroom,
        description: 'Four guests, two beds, living area. RM 260 per night.',
        price: 260,
        stars: 4,
        rating: 8.6,
      ),
      RoomType(
        id: 5,
        name: 'Deluxe Suite',
        icon: Icons.hotel,
        description:
            'Three guests, one king bed, lounge and balcony. RM 380 per night.',
        price: 380,
        stars: 5,
        rating: 9.3,
      ),
      RoomType(
        id: 6,
        name: 'Royal Suite',
        icon: Icons.apartment,
        description:
            'Four guests, two bedrooms, private pool. RM 470 per night.',
        price: 470,
        stars: 5,
        rating: 9.6,
        limitedOffer: true,
      ),
    ];

/// Rooms inside the price range, sorted by [sortBy]. The first result
/// starts open. Ties are broken by [RoomType.id] so the order is stable.
List<RoomType> buildRooms({
  int minPrice = kMinRoomPrice,
  int maxPrice = kMaxRoomPrice,
  SortOption sortBy = SortOption.bestMatch,
}) {
  final rooms = _catalog()
      .where((r) => r.price >= minPrice && r.price <= maxPrice)
      .toList();

  rooms.sort((a, b) {
    final result = switch (sortBy) {
      SortOption.bestMatch => 0,
      SortOption.stars => b.stars.compareTo(a.stars),
      SortOption.lowestPrice => a.price.compareTo(b.price),
      SortOption.highestPrice => b.price.compareTo(a.price),
      SortOption.limitedOffer =>
        (b.limitedOffer ? 1 : 0).compareTo(a.limitedOffer ? 1 : 0),
      SortOption.topRated => b.rating.compareTo(a.rating),
    };
    return result != 0 ? result : a.id.compareTo(b.id);
  });

  if (rooms.isNotEmpty) rooms.first.isExpanded = true;
  return rooms;
}

/// e.g. "1 room, 2 adults, 0 children"
String guestSummary(int rooms, int adults, int children) {
  final roomText = rooms == 1 ? 'room' : 'rooms';
  final adultText = adults == 1 ? 'adult' : 'adults';
  final childText = children == 1 ? 'child' : 'children';
  return '$rooms $roomText, $adults $adultText, $children $childText';
}