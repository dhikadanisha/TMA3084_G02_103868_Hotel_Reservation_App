import 'package:flutter/material.dart';

import 'room_type.dart';

import 'map_screen.dart';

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
  });

  final String location;
  final String checkIn;
  final String checkOut;
  final int roomCount;
  final int adultCount;
  final int childCount;
  final int minPrice;
  final int maxPrice;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  SortOption _sortBy = SortOption.bestMatch;
  late List<RoomType> _rooms;

  List<RoomType> _buildRooms() => buildRooms(
    minPrice: widget.minPrice,
    maxPrice: widget.maxPrice,
    sortBy: _sortBy,
  );

  @override
  void initState() {
    super.initState();
    _rooms = _buildRooms();
  }

  // Sorting again rebuilds the list, so the first result starts open.
  void _changeSort(SortOption option) {
    setState(() {
      _sortBy = option;
      _rooms = _buildRooms();
    });
  }

  Future<void> _reserve(RoomType room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm reservation'),
          content: Text(
            'Reserve ${room.name} at RM ${room.price} per night?\n'
            '${widget.checkIn} - ${widget.checkOut}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmed != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${room.name} reserved')));
  }

  Widget _sortCell(SortOption option) {
    final selected = option == _sortBy;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      key: Key('sort_${option.name}'),
      onTap: () => _changeSort(option),
      child: Container(
        color: selected ? scheme.primaryContainer : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(option.label)),
          ],
        ),
      ),
    );
  }

  Widget _sortTable() {
    const options = SortOption.values;
    return Table(
      border: TableBorder.all(color: Theme.of(context).colorScheme.outline),
      children: [
        for (var i = 0; i < options.length; i += 2)
          TableRow(
            children: [_sortCell(options[i]), _sortCell(options[i + 1])],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        actions: [
          IconButton(
            tooltip: 'View Map',
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HotelMapScreen()),
              );
            },
          ),
        ],
      ),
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
                  Text(
                    guestSummary(
                      widget.roomCount,
                      widget.adultCount,
                      widget.childCount,
                    ),
                  ),
                  Text('Price: RM${widget.minPrice} - RM${widget.maxPrice}'),
                  const SizedBox(height: 16),
                  Text('Sort by:', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _sortTable(),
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
                    body: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: Text(room.description),
                          subtitle: Text(
                            '${room.stars} stars | Guest rating ${room.rating}/10'
                            '${room.limitedOffer ? ' | Limited time offer' : ''}',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton(
                              key: Key('reserve_${room.id}'),
                              onPressed: () => _reserve(room),
                              child: const Text('Reserve'),
                            ),
                          ),
                        ),
                      ],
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
