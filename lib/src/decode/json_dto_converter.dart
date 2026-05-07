import 'dart:async';
import 'dart:convert';
import '../exception.dart';

class JsonDtoConverter<T> extends Converter<dynamic, Iterable<T>> {
  const JsonDtoConverter({required this.fromJson});
  final T Function(Map<String, dynamic>) fromJson;

  @override
  Iterable<T> convert(dynamic input) {
    if (input is Map<String, dynamic>) {
      return [fromJson(input)];
    } else if (input is List<dynamic>) {
      return input.whereType<Map<String, dynamic>>().map(fromJson);
    } else {
      throw BadConversionException(
        'Expected Map<String, dynamic>, got ${input.runtimeType}',
      );
    }
  }

  Stream<T> bindStream(Stream<dynamic> stream) {
    return stream.expand<T>((data) {
      try {
        final converted = convert(data);
        return converted;
      } catch (e) {
        throw BadConversionException('DTO conversion error: $e');
      }
    });
  }
}
