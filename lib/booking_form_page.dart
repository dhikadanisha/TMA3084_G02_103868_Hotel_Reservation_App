import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

import 'reservation_service.dart';

import 'ai_screen.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();

  DateTime? _checkIn;
  DateTime? _checkOut;
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;
  RangeValues _price = RangeValues(
    kMinRoomPrice.toDouble(),
    kMaxRoomPrice.toDouble(),
  );
  bool _accepted = false;

  @override
  void dispose() {
    _locationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // ---------- small helpers ----------

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  String _format(DateTime d) =>
      MaterialLocalizations.of(context).formatShortDate(d);

  // ---------- date pickers (showDatePicker) ----------

  Future<void> _pickCheckIn() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? today,
      firstDate: today,
      lastDate: _addDays(today, 365),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      // A check-out on or before the new check-in is no longer valid.
      if (_checkOut != null && !_checkOut!.isAfter(picked)) {
        _checkOut = null;
      }
    });
  }

  Future<void> _pickCheckOut() async {
    final base = _checkIn ?? _today();
    final first = _addDays(base, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkOut ?? first,
      firstDate: first,
      lastDate: _addDays(base, 365),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkOut = picked;
    });
  }

  // ---------- rooms, adults, children (modal bottom sheet) ----------

  void _openGuestsSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            // Update the page and the sheet together.
            void update(VoidCallback change) {
              setState(change);
              setSheetState(() {});
            }

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rooms and guests',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _counterRow(
                    'Rooms',
                    _rooms,
                    1,
                    5,
                    (v) => update(() => _rooms = v),
                  ),
                  _counterRow(
                    'Adults',
                    _adults,
                    1,
                    10,
                    (v) => update(() => _adults = v),
                  ),
                  _counterRow(
                    'Children',
                    _children,
                    0,
                    6,
                    (v) => update(() => _children = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _counterRow(
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) {
    final name = label.toLowerCase();
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
        IconButton(
          key: Key('${name}_remove'),
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        Text('$value', style: const TextStyle(fontSize: 16)),
        IconButton(
          key: Key('${name}_add'),
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }

  // ---------- submit ----------

  // Pop-up listing every problem in the form.
  void _showErrorDialog(List<String> errors) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.error_outline),
          title: const Text('Please fix the following'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final message in errors)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('\u2022  '),
                      Expanded(child: Text(message)),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    // Same order as the screen, top to bottom.
    final errors = <String?>[
      validateLocation(_locationController.text),
      validateCheckIn(_checkIn),
      validateCheckOut(_checkIn, _checkOut),
      validateName(_nameController.text),
      validatePhone(_phoneController.text),
      validateAge(_ageController.text),
      validateEmail(_emailController.text),
      validateAgreement(_accepted),
    ].whereType<String>().toList();

    if (errors.isNotEmpty) {
      _showErrorDialog(errors);
      return;
    }

    final guest = _nameController.text.trim();
    var message = 'Booking saved for $guest';
    try {
      await ReservationService.save(
        location: _locationController.text.trim(),
        checkIn: _checkIn!,
        checkOut: _checkOut!,
        guestName: guest,
        phone: _phoneController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        email: _emailController.text.trim(),
        rooms: _rooms,
        adults: _adults,
        children: _children,
      );
    } catch (_) {
      message = 'Could not save the booking to the cloud';
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          location: _locationController.text.trim(),
          checkIn: _format(_checkIn!),
          checkOut: _format(_checkOut!),
          roomCount: _rooms,
          adultCount: _adults,
          childCount: _children,
          minPrice: _price.start.round(),
          maxPrice: _price.end.round(),
        ),
      ),
    );
  }

  // ---------- reusable pieces ----------

  InputDecoration _decoration(
    String label, {
    IconData? icon,
    String? hint,
    double radius = 30,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
    );
  }

  ButtonStyle get _pillStyle => OutlinedButton.styleFrom(
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    alignment: Alignment.centerLeft,
  );

  Widget _dateButton({
    required Key key,
    required String label,
    required DateTime? value,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(label),
        ),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: key,
            style: _pillStyle,
            onPressed: onPressed,
            icon: const Icon(Icons.calendar_month),
            label: Text(value == null ? 'Date' : _format(value)),
          ),
        ),
      ],
    );
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book your stay'),
        actions: [
          IconButton(
            tooltip: 'Ask Gemini',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => AiScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Location
              TextFormField(
                key: const Key('locationField'),
                controller: _locationController,
                decoration: _decoration('Location', icon: Icons.search),
              ),
              const SizedBox(height: 16),

              // From / To
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _dateButton(
                      key: const Key('checkInButton'),
                      label: 'From',
                      value: _checkIn,
                      onPressed: _pickCheckIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dateButton(
                      key: const Key('checkOutButton'),
                      label: 'To',
                      value: _checkOut,
                      onPressed: _pickCheckOut,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Rooms, adults, children
              OutlinedButton.icon(
                key: const Key('guestsButton'),
                style: _pillStyle,
                onPressed: _openGuestsSheet,
                icon: const Icon(Icons.person_outline),
                label: Text(guestSummary(_rooms, _adults, _children)),
              ),
              const SizedBox(height: 24),

              // Price range
              Text('Price', style: theme.textTheme.titleMedium),
              Text('RM${_price.start.round()} - RM${_price.end.round()}'),
              RangeSlider(
                key: const Key('priceSlider'),
                values: _price,
                min: kMinRoomPrice.toDouble(),
                max: kMaxRoomPrice.toDouble(),
                divisions: (kMaxRoomPrice - kMinRoomPrice) ~/ 10,
                labels: RangeLabels(
                  'RM${_price.start.round()}',
                  'RM${_price.end.round()}',
                ),
                onChanged: (RangeValues values) =>
                    setState(() => _price = values),
              ),
              const SizedBox(height: 24),

              // Guest Profile
              Text('Guest Profile', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('nameField'),
                controller: _nameController,
                keyboardType: TextInputType.name,
                decoration: _decoration('Name', radius: 8),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('phoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone number', radius: 8),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('ageField'),
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: _decoration('Age', radius: 8),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('emailField'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('Email', radius: 8),
              ),
              const SizedBox(height: 8),

              // Policy (not a form field, so its error is shown by hand)
              CheckboxListTile(
                title: const Text('I accept the hotel policy'),
                value: _accepted,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _accepted = value ?? false;
                  });
                },
              ),
              const SizedBox(height: 16),

              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const Key('searchButton'),
                  onPressed: _submit,
                  child: const Text('Search'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
