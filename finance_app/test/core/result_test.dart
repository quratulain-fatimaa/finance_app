import 'package:flutter_test/flutter_test.dart';
import 'package:finance_app/core/errors/failure.dart';
import 'package:finance_app/core/utils/result.dart';

void main() {
  group('Result', () {
    test('Success.isSuccess is true and exposes data via when', () {
      const result = Success<int>(42);
      expect(result.isSuccess, true);
      final value = result.when(success: (d) => d, error: (_) => -1);
      expect(value, 42);
    });

    test('Error.isSuccess is false and exposes failure via when', () {
      const result = Error<int>(ValidationFailure('bad input'));
      expect(result.isSuccess, false);
      final message = result.when(
        success: (_) => 'no error',
        error: (f) => f.message,
      );
      expect(message, 'bad input');
    });
  });
}
