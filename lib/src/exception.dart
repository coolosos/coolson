import 'package:json_schema/json_schema.dart';

/// An exception thrown when a request is malformed or contains invalid data.
///
/// This is typically used by data conversion extensions to signal that the
/// request body or parameters could not be parsed into the expected format.
class BadConversionException implements Exception {
  const BadConversionException(this.message);
  final String message;

  @override
  String toString() => 'BadRequestException: $message';
}

class SchemaValidationException implements Exception {
  SchemaValidationException(this._validationResult);

  final ValidationResults _validationResult;

  String get message => toString();

  @override
  String toString() =>
      'JSON schema validation failed. Errors: ${_validationResult.errors.join(", ")}, warnings: ${_validationResult.warnings.join(", ")}';
}
