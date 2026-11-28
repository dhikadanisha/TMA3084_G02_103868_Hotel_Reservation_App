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

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Please enter your email';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!pattern.hasMatch(email)) return 'Enter a valid email address';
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

/// Whole years between [birthDate] and [today].
int ageFromBirthDate(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  final hadBirthdayThisYear = today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthdayThisYear) age--;
  return age;
}

/// The guest must have chosen a date of birth and be at least 18.
/// [today] can be passed in so tests do not depend on the real clock.
String? validateAge(DateTime? birthDate, {DateTime? today}) {
  if (birthDate == null) return 'Choose your date of birth';
  final age = ageFromBirthDate(birthDate, today ?? DateTime.now());
  if (age < 18) return 'Guest must be at least 18 years old';
  return null;
}