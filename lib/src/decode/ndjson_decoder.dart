import 'dart:convert';

class NdJsonDecoder<BODY> extends Converter<String, Iterable<BODY>> {
  const NdJsonDecoder(this.fromJson);
  final BODY Function(Map<String, dynamic>) fromJson;

  @override
  Iterable<BODY> convert(String input) {
    final lines = LineSplitter.split(input).where((l) => l.trim().isNotEmpty);
    return lines.map((line) {
      final json = jsonDecode(line) as Map<String, dynamic>;
      return fromJson(json);
    }).cast<BODY>();
  }

  Stream<BODY> decodeNdJsonStream(Stream<String> lineStream) {
    return lineStream
        .where((line) => line.trim().isNotEmpty)
        .map((line) {
          final json = jsonDecode(line) as Map<String, dynamic>;
          return fromJson(json);
        });
  }

  Stream<BODY> decodeStream(Stream<String> lineStream) {
    return lineStream.where((line) => line.trim().isNotEmpty).map((line) {
      final json = jsonDecode(line) as Map<String, dynamic>;
      return fromJson(json);
    });
  }
}
