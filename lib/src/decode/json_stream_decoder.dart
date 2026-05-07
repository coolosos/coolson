import 'dart:async';
import 'dart:convert';

import 'package:json_schema/json_schema.dart';
import '../exception.dart';

typedef Mapper<T> = T Function(Map<String, dynamic> data);

abstract class JsonStreamDecoder<T> {
  const JsonStreamDecoder(this.fromJson, {this.schema});

  final Mapper<T> fromJson;
  final JsonSchema? schema;

  Stream<T> decodeStream(Stream<List<int>> byteStream, {Encoding? encoding}) {
    return (encoding?.decoder ?? const Utf8Decoder())
        .fuse(const JsonDecoder())
        .bind(byteStream)
        .expand<T>((data) {
          if (schema case final schema?) {
            final validationResult = schema.validate(data);
            if (!validationResult.isValid) {
              throw SchemaValidationException(validationResult);
            }
          }
          if (data is List) {
            final result = <T>[];
            for (var i = 0; i < data.length; i++) {
              final element = data[i];
              if (element is Map<String, dynamic>) {
                result.add(fromJson(element));
              } else {
                throw BadConversionException(
                  'Element $i is not a JSON object (${element.runtimeType})',
                );
              }
            }
            return result;
          } else if (data is Map<String, dynamic>) {
            return [fromJson(data)];
          }
          throw BadConversionException(
            'Expected JSON object or array, got ${data.runtimeType}',
          );
        });
  }

  Iterable<T> decodeIterable(List<int> bytes, {Encoding? encoding}) {
    final decoder = encoding?.decoder ?? const Utf8Decoder();
    final decoded = decoder.convert(bytes);
    final json = jsonDecode(decoded);
    if (json is Map<String, dynamic>) {
      return [fromJson(json)];
    }
    return (json as List)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .cast<T>();
  }

  /// Same as [decodeIterable] but accepts JSON string directly.
  Iterable<T> decode(String jsonString) {
    final json = jsonDecode(jsonString);
    if (json is Map<String, dynamic>) {
      return [fromJson(json)];
    }
    return (json as List)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .cast<T>();
  }

  Future<dynamic> convert(Stream<List<int>> byteStream, {Encoding? encoding});
}
