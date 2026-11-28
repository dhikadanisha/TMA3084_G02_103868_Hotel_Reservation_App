import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects a name with fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects null and empty', () {
      expect(validateEmail(null), 'Please enter your email');
      expect(validateEmail(''), 'Please enter your email');
    });

    test('rejects an address without a domain', () {
      expect(validateEmail('ali@'), 'Enter a valid email address');
      expect(validateEmail('ali.mail.com'), 'Enter a valid email address');
    });

    test('accepts a valid address', () {
      expect(validateEmail('ali@mail.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects null and empty', () {
      expect(validatePhone(null), 'Please enter your phone number');
      expect(validatePhone('  '), 'Please enter your phone number');
    });

    test('rejects fewer than 10 digits', () {
      expect(validatePhone('012345678'), 'Use 10 or 11 digits, numbers only');
    });

    test('rejects letters, dashes and more than 11 digits', () {
      expect(validatePhone('012-3456789'), 'Use 10 or 11 digits, numbers only');
      expect(validatePhone('012345678901'), 'Use 10 or 11 digits, numbers only');
    });

    test('accepts 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateLocation', () {
    test('rejects null and blank', () {
      expect(validateLocation(null), 'Please enter a location');
      expect(validateLocation('   '), 'Please enter a location');
    });

    test('accepts a place name', () {
      expect(validateLocation('Kuching'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects no date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts a date', () {
      expect(validateCheckIn(DateTime(2026, 11, 28)), isNull);
    });
  });

  group('validateCheckOut', () {
    final checkIn = DateTime(2026, 11, 27);

    test('rejects no date', () {
      expect(validateCheckOut(checkIn, null), 'Choose a check-out date');
    });

    test('rejects the same day or an earlier day', () {
      expect(validateCheckOut(checkIn, DateTime(2026, 11, 27)),
          'Check-out must be after check-in');
      expect(validateCheckOut(checkIn, DateTime(2026, 11, 26)),
          'Check-out must be after check-in');
    });

    test('accepts a day after check-in', () {
      expect(validateCheckOut(checkIn, DateTime(2026, 11, 28)), isNull);
    });

    test('accepts any check-out while check-in is still empty', () {
      expect(validateCheckOut(null, DateTime(2026, 11, 28)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects when not accepted', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts when ticked', () {
      expect(validateAgreement(true), isNull);
    });
  });

  group('ageFromBirthDate', () {
    final today = DateTime(2026, 11, 27);

    test('birthday not reached yet this year', () {
      expect(ageFromBirthDate(DateTime(2000, 12, 1), today), 25);
    });

    test('birthday is today or already passed', () {
      expect(ageFromBirthDate(DateTime(2000, 11, 27), today), 26);
      expect(ageFromBirthDate(DateTime(2000, 1, 5), today), 26);
    });
  });

  group('validateAge', () {
    final today = DateTime(2026, 11, 27);

    test('rejects no date of birth', () {
      expect(validateAge(null, today: today), 'Choose your date of birth');
    });

    test('rejects a guest under 18', () {
      expect(validateAge(DateTime(2008, 11, 28), today: today),
          'Guest must be at least 18 years old');
    });

    test('accepts a guest who is exactly 18 or older', () {
      expect(validateAge(DateTime(2008, 11, 27), today: today), isNull);
      expect(validateAge(DateTime(1990, 6, 15), today: today), isNull);
    });
  });
}