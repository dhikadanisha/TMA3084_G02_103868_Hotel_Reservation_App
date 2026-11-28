import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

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
  DateTime? _birthDate;
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;
  RangeValues _price = RangeValues(
    kMinRoomPrice.toDouble(),
    kMaxRoomPrice.toDouble(),
  );
  SortOption _sortBy = SortOption.bestMatch;
  bool _accepted = false;
  String? _checkInError;
  String? _checkOutError;
  String? _policyError;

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
      _checkInError = null;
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
      _checkOutError = null;
    });
  }

  Future<void> _pickBirthDate() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _birthDate ?? DateTime(today.year - 25, today.month, today.day),
      firstDate: DateTime(today.year - 100),
      lastDate: today,
      helpText: 'Select date of birth',
    );
    if (!mounted || picked == null) return;
    setState(() {
      _birthDate = picked;
      _ageController.text = ageFromBirthDate(picked, today).toString();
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
                  _counterRow('Rooms', _rooms, 1, 5,
                      (v) => update(() => _rooms = v)),
                  _counterRow('Adults', _adults, 1, 10,
                      (v) => update(() => _adults = v)),
                  _counterRow('Children', _children, 0, 6,
                      (v) => update(() => _children = v)),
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

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final checkInError = validateCheckIn(_checkIn);
    final checkOutError = validateCheckOut(_checkIn, _checkOut);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _checkInError = checkInError;
      _checkOutError = checkOutError;
      _policyError = policyError;
    });
    if (!formIsValid ||
        checkInError != null ||
        checkOutError != null ||
        policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking saved for $guest')),
    );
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
          sortBy: _sortBy,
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
    required String? error,
    required TextStyle errorStyle,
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
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(error, style: errorStyle),
          ),
      ],
    );
  }

  Widget _sortCell(SortOption option) {
    final selected = option == _sortBy;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      key: Key('sort_${option.name}'),
      onTap: () => setState(() => _sortBy = option),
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
          TableRow(children: [_sortCell(options[i]), _sortCell(options[i + 1])]),
      ],
    );
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorStyle = TextStyle(color: theme.colorScheme.error, fontSize: 12);

    return Scaffold(
      appBar: AppBar(title: const Text('Book your stay')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Location
              TextFormField(
                key: const Key('locationField'),
                controller: _locationController,
                decoration: _decoration('Location', icon: Icons.search),
                validator: validateLocation,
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
                      error: _checkInError,
                      errorStyle: errorStyle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dateButton(
                      key: const Key('checkOutButton'),
                      label: 'To',
                      value: _checkOut,
                      onPressed: _pickCheckOut,
                      error: _checkOutError,
                      errorStyle: errorStyle,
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
              const SizedBox(height: 16),

              // Sort by
              Text('Sort by:', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _sortTable(),
              const SizedBox(height: 24),

              // Guest Profile
              Text('Guest Profile', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('nameField'),
                controller: _nameController,
                keyboardType: TextInputType.name,
                decoration: _decoration('Name', radius: 8),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('phoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone number', radius: 8),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('ageField'),
                controller: _ageController,
                readOnly: true,
                onTap: _pickBirthDate,
                decoration: _decoration(
                  'Age',
                  icon: Icons.calendar_month,
                  hint: 'Tap to choose your date of birth',
                  radius: 8,
                ),
                validator: (_) => validateAge(_birthDate),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('emailField'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('Email', radius: 8),
                validator: validateEmail,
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
                    _policyError = null;
                  });
                },
              ),
              if (_policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(_policyError!, style: errorStyle),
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