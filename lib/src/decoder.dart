// extension RequestBodyParsing on Request {
//   Future<T> bodyAst<T>(T Function(Map<String, dynamic>) fromJson) async {
//     final bodyString = await readAsString();
//     final json = jsonDecode(bodyString) as Map<String, dynamic>;
//     return fromJson(json);
//   }
// }

// extension RequestJsonBody on Request {
//   Future<T> bodyAsf<T>(T Function(Map<String, dynamic>) fromJson) async {
//     final converter = const Utf8Decoder().fuse(const JsonDecoder());
//     final dynamic decoded = await converter.bind(read()).first;

//     if (decoded is! Map<String, dynamic>) {
//       throw FormatException(
//         'Expected a JSON object but got: ${decoded.runtimeType}',
//       );
//     }

//     return fromJson(decoded);
//   }
// }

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
    return stream.transform(
      StreamTransformer.fromHandlers(
        handleData: (data, sink) {
          try {
            if (data is List) {
              for (var i = 0; i < data.length; i++) {
                final element = data[i];
                for (final a in convert(element)) {
                  sink.add(a);
                }
              }
            } else {
              for (final a in convert(data)) {
                sink.add(a);
              }
            }
          } catch (e) {
            sink.addError(e);
          }
        },
        handleError: (error, stackTrace, sink) {
          sink.addError(error, stackTrace);
        },
      ),
    );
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
        .transform<T>(
          StreamTransformer.fromHandlers(
            handleData: (data, sink) {
              if (schema case final schema?) {
                try {
                  final validationResult = schema.validate(data);
                  if (!validationResult.isValid) {
                    sink.addError(SchemaValidationException(validationResult));
                    return;
                  }
                } catch (e) {
                  sink.addError(
                    BadConversionException('DTO conversion error: $e'),
                  );
                  return;
                }
              }
              try {
                if (data is List) {
                  for (var i = 0; i < data.length; i++) {
                    final element = data[i];
                    if (element is Map<String, dynamic>) {
                      sink.add(fromJson(element));
                    } else {
                      sink.addError(
                        BadConversionException(
                          'Element $i is not a JSON object (${element.runtimeType})',
                        ),
                      );
                    }
                  }
                } else if (data is Map<String, dynamic>) {
                  sink.add(fromJson(data));
                } else {
                  sink.addError(
                    BadConversionException(
                      'Expected JSON object or array, got ${data.runtimeType}',
                    ),
                  );
                }
              } catch (e) {
                sink.addError(
                  BadConversionException('DTO conversion error: $e'),
                );
              }
            },
            handleError: (error, stackTrace, sink) {
              sink.addError(
                BadConversionException('JSON decoding error: $error'),
              );
            },
          ),
        );
  }

  Iterable<T> decodeIterable(Uint8List byteStream, {Encoding? encoding}) {
    return (encoding?.decoder ?? const Utf8Decoder())
        .fuse(const JsonDecoder())
        .fuse(JsonDtoConverter(fromJson: fromJson))
        .convert(byteStream);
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
