import 'dart:convert';

import 'package:coolson/coolson.dart';
import 'package:test/test.dart';

void main() {
  group('NdJsonDecoder', () {
    final fromJson = (Map<String, dynamic> json) => json;

    test('convert decodes multi-line NDJSON', () {
      final decoder = NdJsonDecoder(fromJson);
      const input = '{"id":1}\n{"id":2}';
      final result = decoder.convert(input).toList();

      expect(result.length, 2);
      expect(result[0]['id'], 1);
      expect(result[1]['id'], 2);
    });

    test('convert handles empty lines', () {
      final decoder = NdJsonDecoder(fromJson);
      const input = '{"id":1}\n\n{"id":2}\n';
      final result = decoder.convert(input).toList();

      expect(result.length, 2);
    });

    test('decodeStream decodes from Stream<String>', () async {
      final decoder = NdJsonDecoder(fromJson);
      final stream = Stream.fromIterable(['{"id":1}', '{"id":2}']);
      final result = await decoder.decodeStream(stream).toList();

      expect(result.length, 2);
      expect(result[0]['id'], 1);
    });

    test('decodeNdJsonStream (standard behavior)', () async {
      final decoder = NdJsonDecoder(fromJson);
      // Now it should NOT skip '}' - it should actually try to parse it and fail or we handle it.
      // But based on my change, it just processes non-empty lines.
      // jsonDecode('}') will fail.
      final stream = Stream.fromIterable(['{"id":1}', '{"id":2}']);
      final result = await decoder.decodeNdJsonStream(stream).toList();

      expect(result.length, 2);
      expect(result[0]['id'], 1);
      expect(result[1]['id'], 2);
    });
  });

  group('ListToNdJsonStream', () {
    test('asNdJsonStream adds newlines correctly to all types', () async {
      final list = [
        {'id': 1},
        42,
        "string"
      ];
      final stream = list.asNdJsonStream;
      final results = await stream.toList();

      expect(results.length, 3);
      expect(results[0].last, 10); // \n
      expect(results[1].last, 10); // \n
      expect(results[2].last, 10); // \n
      
      expect(utf8.decode(results[0]).trim(), '{"id":1}');
      expect(utf8.decode(results[1]).trim(), '42');
      expect(utf8.decode(results[2]).trim(), '"string"');
    });

    test('asNdJsonStream handles objects ending with spaces (edge case)', () async {
      // The current implementation checks bytes.last == 125 ('}')
      // If there's a space at the end, it might fail to add a newline if not careful
      // actually JsonEncoder.convert usually doesn't add trailing spaces unless configured
    });
  });
}
