// Pure validation functions. Each returns null when the value is valid,
// or the error message to show under the field.

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Please enter your name';
  if (name.length < 3) return 'Name must have at least 3 characters';
  return null;
}

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Please enter your phone number';
  if (!RegExp(r'^\d{10,11}$').hasMatch(phone)) {
    return 'Use 10 or 11 digits, numbers only';
  }
  return null;
}

/// Only Gmail addresses are accepted, e.g. ali@gmail.com
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Please enter your gmail';
  final pattern = RegExp(r'^[a-z0-9._%+\-]+@gmail\.com$', caseSensitive: false);
  if (!pattern.hasMatch(email)) {
    return 'Please enter the correct format of gmail';
  }
  return null;
}

String? validateLocation(String? value) {
  final location = value?.trim() ?? '';
  if (location.isEmpty) return 'Please enter a location';
  return null;
}

String? validateCheckIn(DateTime? checkIn) {
  if (checkIn == null) return 'Choose a check-in date';
  return null;
}

String? validateCheckOut(DateTime? checkIn, DateTime? checkOut) {
  if (checkOut == null) return 'Choose a check-out date';
  if (checkIn != null && !checkOut.isAfter(checkIn)) {
    return 'Check-out must be after check-in';
  }
  return null;
}

String? validateAgreement(bool accepted) {
  if (!accepted) return 'Please accept the hotel policy';
  return null;
}

/// The guest types their age. 18 or older is accepted, up to 120.
String? validateAge(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Please enter your age';
  final age = int.tryParse(text);
  if (age == null || age < 18) return 'Age must be above 18';
  if (age > 120) return 'Enter a valid age';
  return null;
}
