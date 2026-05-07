import 'dart:convert';
import 'json_stream_decoder.dart';

class FirstJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const FirstJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<BODY> convert(Stream<List<int>> byteStream, {Encoding? encoding}) =>
      decodeStream(byteStream, encoding: encoding).first;
}
