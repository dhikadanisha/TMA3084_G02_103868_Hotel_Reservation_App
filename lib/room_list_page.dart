import 'package:flutter/material.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.location,
    required this.checkIn,
    required this.checkOut,
    required this.roomCount,
    required this.adultCount,
    required this.childCount,
    required this.minPrice,
    required this.maxPrice,
    required this.sortBy,
  });

  final String location;
  final String checkIn;
  final String checkOut;
  final int roomCount;
  final int adultCount;
  final int childCount;
  final int minPrice;
  final int maxPrice;
  final SortOption sortBy;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(
      minPrice: widget.minPrice,
      maxPrice: widget.maxPrice,
      sortBy: widget.sortBy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.location, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('${widget.checkIn} - ${widget.checkOut}'),
                  Text(guestSummary(
                    widget.roomCount,
                    widget.adultCount,
                    widget.childCount,
                  )),
                  Text(
                    'RM${widget.minPrice} - RM${widget.maxPrice}'
                    '  |  Sorted by ${widget.sortBy.label}',
                  ),
                ],
              ),
            ),
            if (_rooms.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No rooms match your price range'),
              )
            else
              ExpansionPanelList(
                expansionCallback: (int index, bool isExpanded) {
                  // Flip the stored value, so it works whichever state
                  // the callback reports.
                  setState(() {
                    _rooms[index].isExpanded = !_rooms[index].isExpanded;
                  });
                },
                children: _rooms.map<ExpansionPanel>((RoomType room) {
                  return ExpansionPanel(
                    isExpanded: room.isExpanded,
                    canTapOnHeader: true,
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                        leading: Icon(room.icon),
                        title: Text(room.name),
                        trailing: Text('RM ${room.price}'),
                      );
                    },
                    body: ListTile(
                      title: Text(room.description),
                      subtitle: Text(
                        '${room.stars} stars | Guest rating ${room.rating}/10'
                        '${room.limitedOffer ? ' | Limited time offer' : ''}',
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}