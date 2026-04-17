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
