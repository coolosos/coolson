import 'dart:convert';
import 'dart:typed_data';

const utf8Encoder = Utf8Encoder();

final class Uint8ListUtf8Encoder extends Converter<String, Uint8List> {
  const Uint8ListUtf8Encoder();
  @override
  Uint8List convert(String input) {
    return Uint8List.fromList(utf8Encoder.convert(input));
  }

  @override
  Sink<String> startChunkedConversion(Sink<Uint8List> sink) {
    return utf8Encoder.startChunkedConversion(sink);
  }
}
