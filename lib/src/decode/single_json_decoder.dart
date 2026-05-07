import 'dart:convert';
import 'json_stream_decoder.dart';

class SingleJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const SingleJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<BODY> convert(Stream<List<int>> byteStream, {Encoding? encoding}) =>
      decodeStream(byteStream, encoding: encoding).single;
}
