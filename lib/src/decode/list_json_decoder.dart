import 'dart:convert';
import 'json_stream_decoder.dart';

class ListJsonDecoder<BODY> extends JsonStreamDecoder<BODY> {
  const ListJsonDecoder(super.fromJson, {super.schema});

  @override
  Future<List<BODY>> convert(
    Stream<List<int>> byteStream, {
    Encoding? encoding,
  }) => decodeStream(byteStream, encoding: encoding).toList();
}
