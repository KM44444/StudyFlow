import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/utils/validators.dart';

void main() {
  group('Input validation tests', () {
    test('Valid email', () {
      expect(Validators.email('student@example.com'), isNull);
    });

    test('Invalid email', () {
      expect(Validators.email('invalid-email'), isNotNull);
    });

    test('Short password', () {
      expect(Validators.password('123'), isNotNull);
    });

    test('Valid password', () {
      expect(Validators.password('12345678'), isNull);
    });

    test('Empty name', () {
      expect(Validators.name(''), isNotNull);
    });

    test('Valid name', () {
      expect(Validators.name('Amir'), isNull);
    });
  });
}
