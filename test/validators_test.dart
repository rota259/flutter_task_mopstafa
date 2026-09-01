import 'package:flutter_test/flutter_test.dart';
import 'package:za2zo2a/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts a well-formed address', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@nodot'), isNotNull);
    });
  });

  group('Validators.phone (Egyptian mobile)', () {
    test('accepts valid numbers with and without +20', () {
      expect(Validators.phone('01012345678'), isNull);
      expect(Validators.phone('+201112345678'), isNull);
      expect(Validators.phone('0122 345 6789'.replaceAll(' ', '')), isNull);
    });

    test('rejects wrong prefixes and lengths', () {
      expect(Validators.phone(''), isNotNull);
      expect(Validators.phone('0131234567'), isNotNull); // 013 not valid
      expect(Validators.phone('12345'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires at least 6 characters', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });
  });

  group('Validators.name', () {
    test('requires a non-trivial name', () {
      expect(Validators.name('Amr'), isNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('   '), isNotNull);
    });
  });

  group('Validators.year', () {
    test('accepts a plausible vehicle year', () {
      final now = DateTime.now().year;
      expect(Validators.year('$now'), isNull);
      expect(Validators.year('1980'), isNull);
    });

    test('rejects out-of-range or non-numeric years', () {
      expect(Validators.year('1979'), isNotNull);
      expect(Validators.year('abcd'), isNotNull);
      expect(Validators.year(''), isNotNull);
    });
  });

  group('Validators.required', () {
    test('flags empty values with the field name', () {
      expect(Validators.required('x'), isNull);
      expect(Validators.required('', field: 'City'), contains('City'));
    });
  });
}
