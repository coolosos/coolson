import 'package:coolson/coolson.dart';
import 'package:test/test.dart';

void main() {
  group('BadConversionException', () {
    test('toString returns formatted message', () {
      final exception = BadConversionException('test message');
      expect(exception.toString(), contains('test message'));
    });

    test('constructor stores message', () {
      final exception = BadConversionException('error details');
      expect(exception.message, equals('error details'));
    });
  });

  group('SchemaValidationException', () {
    test('toString includes errors and warnings', () {
      final schema = JsonSchema.create({'type': 'object'});
      final validationResult = schema.validate({'type': 'string'});
      final exception = SchemaValidationException(validationResult);

      expect(exception.toString(), contains('validation failed'));
      expect(exception.message, equals(exception.toString()));
    });

    test('constructor stores validation result', () {
      final schema = JsonSchema.create({'type': 'object'});
      final validationResult = schema.validate({});
      final exception = SchemaValidationException(validationResult);

      expect(exception.message, contains('validation failed'));
    });
  });
}
