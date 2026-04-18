part of '../coolson.dart';

/// Extends [Map] to provide a convenient way to stream it as a JSON object.
///
/// This is a utility for response generation, ensuring that map-based responses
/// are correctly encoded and streamed.
extension MapToResponse on Map<String, dynamic> {
  Stream<List<int>> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }

  List<int> get asJson {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.convert(this);
  }
}

/// Extends [List] to provide a convenient way to stream it as a JSON array.
///
/// This is a utility for response generation, ensuring that list-based responses
/// are correctly encoded and streamed.
extension ListToResponse on List {
  Stream<List<int>> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }
}

extension Uint8ListToResponse on Uint8List {
  Stream<Uint8List> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }
}

/// Extends [List] to provide NDJSON (newline-delimited JSON) streaming.
///
/// Each element becomes a separate line - ideal for true streaming processing.
extension ListToNdJsonStream on List {
  /// Returns a stream where each element is a newline-terminated JSON line.
  /// The result is NOT a JSON array - each line is a standalone JSON object.
  Stream<List<int>> get asNdJsonStream {
    final encoder = const JsonEncoder();
    final utf8 = const Utf8Encoder();

    return Stream.fromIterable(this).map((element) {
      final json = encoder.convert(element);
      final bytes = utf8.convert(json);
      // Add newline - remove trailing if present
      if (bytes.last == 125) {
        // }
        return [...bytes, 10]; // \n
      }
      return bytes;
    });
  }
}

const utf8Encoder = Utf8Encoder();

final class Uint8ListUtf8Encoder extends Converter<String, Uint8List> {
  const Uint8ListUtf8Encoder();
  @override
  Uint8List convert(String input) {
    return utf8Encoder.convert(input);
  }

  @override
  Sink<String> startChunkedConversion(Sink<Uint8List> sink) {
    return utf8Encoder.startChunkedConversion(sink);
  }
}
