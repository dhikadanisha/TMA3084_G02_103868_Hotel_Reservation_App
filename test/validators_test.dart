import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null, empty and blank', () {
      expect(validateName(null), 'Please enter your name');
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
    const wrongFormat = 'Please enter the correct format of gmail';

    test('rejects null and empty', () {
      expect(validateEmail(null), 'Please enter your gmail');
      expect(validateEmail(''), 'Please enter your gmail');
    });

    test('rejects an address that is not a Gmail address', () {
      expect(validateEmail('ali@'), wrongFormat);
      expect(validateEmail('ali.gmail.com'), wrongFormat);
      expect(validateEmail('ali@mail.com'), wrongFormat);
      expect(validateEmail('@gmail.com'), wrongFormat);
    });

    test('accepts a Gmail address', () {
      expect(validateEmail('ali@gmail.com'), isNull);
      expect(validateEmail('  Ali.Hassan99@Gmail.com '), isNull);
    });
  });

  group('validatePhone', () {
    const wrongFormat = 'Use 10 or 11 digits, numbers only';

    test('rejects null and empty', () {
      expect(validatePhone(null), 'Please enter your phone number');
      expect(validatePhone('  '), 'Please enter your phone number');
    });

    test('rejects fewer than 10 digits', () {
      expect(validatePhone('012345678'), wrongFormat);
    });

    test('rejects letters, dashes and more than 11 digits', () {
      expect(validatePhone('012-3456789'), wrongFormat);
      expect(validatePhone('012345678901'), wrongFormat);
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
      expect(
        validateCheckOut(checkIn, DateTime(2026, 11, 27)),
        'Check-out must be after check-in',
      );
      expect(
        validateCheckOut(checkIn, DateTime(2026, 11, 26)),
        'Check-out must be after check-in',
      );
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

  group('validateAge', () {
    const tooYoung = 'Age must be above 18';

    test('rejects null and empty', () {
      expect(validateAge(null), 'Please enter your age');
      expect(validateAge('  '), 'Please enter your age');
    });

    test('rejects text that is not a whole number', () {
      expect(validateAge('abc'), tooYoung);
      expect(validateAge('2.5'), tooYoung);
    });

    test('rejects a guest under 18', () {
      expect(validateAge('17'), tooYoung);
      expect(validateAge('0'), tooYoung);
    });

    test('rejects an age above 120', () {
      expect(validateAge('121'), 'Enter a valid age');
    });

    test('accepts 18 up to 120', () {
      expect(validateAge('18'), isNull);
      expect(validateAge(' 25 '), isNull);
      expect(validateAge('120'), isNull);
    });
  });
}
