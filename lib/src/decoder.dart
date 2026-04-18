part of '../coolson.dart';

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
        if (data is List) {
          return converted;
        }
        return converted;
      } catch (e) {
        throw BadConversionException('DTO conversion error: $e');
      }
    });
  }
}

typedef Mapper<T> = T Function(Map<String, dynamic> data);

/// Defines the contract for a strategy that converts a request body stream
/// into a Dart object or a list of objects.
///
/// This abstraction is independent of the Shelf `Request` object, operating
/// directly on Dart primitives. This makes the conversion logic more focused,
/// reusable, and easier to test.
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

  Iterable<T> decodeIterable(Uint8List byteStream, {Encoding? encoding}) {
    final decoder = encoding?.decoder ?? const Utf8Decoder();
    final decoded = decoder.convert(byteStream);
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

  /// Transforms a byte stream into the target type [T].
  Future<dynamic> convert(Stream<List<int>> byteStream, {Encoding? encoding});
}

/// A [JsonStreamDecoder] strategy that converts the stream into a single object.
///
/// It expects the request body to be a single JSON object.
class SingleJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const SingleJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<BODY> convert(Stream<List<int>> byteStream, {Encoding? encoding}) =>
      decodeStream(byteStream, encoding: encoding).single;
}

/// A [JsonStreamDecoder] strategy that converts the stream into a list of objects.
///
/// It expects the request body to be a JSON array of objects.
class ListJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const ListJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<List<BODY>> convert(
    Stream<List<int>> byteStream, {
    Encoding? encoding,
  }) => decodeStream(byteStream, encoding: encoding).toList();
}

/// A [FirstJsonDecoder] strategy that converts the stream into a list of objects.
///
/// It expects the request body to be a JSON array of objects and get the first element.
class FirstJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const FirstJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<BODY> convert(Stream<List<int>> byteStream, {Encoding? encoding}) =>
      decodeStream(byteStream, encoding: encoding).first;
}

/// NDJSON Stream Decoder - processes one object per line.
/// Ideal for true streaming when each JSON object is on its own line.
class NdJsonDecoder<BODY> extends Converter<String, Iterable<BODY>> {
  const NdJsonDecoder(this.fromJson);
  final BODY Function(Map<String, dynamic>) fromJson;

  @override
  Iterable<BODY> convert(String input) {
    final lines = input
        .split('\n')
        .where((l) => l.trim().isNotEmpty && !l.startsWith('}'));
    return lines.map((line) {
      final json = jsonDecode(line) as Map<String, dynamic>;
      return fromJson(json);
    }).cast<BODY>();
  }

  /// Decodes from a stream where each line is a JSON object.
  Stream<BODY> decodeNdJsonStream(Stream<String> lineStream) {
    return lineStream
        .where((line) => line.trim().isNotEmpty && !line.startsWith('}'))
        .map((line) {
          final json = jsonDecode(line) as Map<String, dynamic>;
          return fromJson(json);
        });
  }

  /// Decodes from a stream of lines (each line is a JSON object).
  Stream<BODY> decodeStream(Stream<String> lineStream) {
    return lineStream.where((line) => line.trim().isNotEmpty).map((line) {
      final json = jsonDecode(line) as Map<String, dynamic>;
      return fromJson(json);
    });
  }
}
