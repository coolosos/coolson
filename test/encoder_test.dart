import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:coolson/coolson.dart';
import 'package:test/test.dart';

void main() {
  group('MapToResponse', () {
    test('asJsonStream returns Stream of bytes', () {
      final map = {'key': 'value', 'number': 42};
      final stream = map.asJsonStream;

      expect(stream, isA<Stream<List<int>>>());
    });

    test('asJson encodes correctly', () {
      final map = {'key': 'value', 'number': 42};
      final bytes = map.asJson;

      final decoded =
          jsonDecode(String.fromCharCodes(bytes)) as Map<String, dynamic>;
      expect(decoded['key'], equals('value'));
      expect(decoded['number'], equals(42));
    });

    test('asJson returns List of bytes', () {
      final map = {'key': 'value'};
      final bytes = map.asJson;

      expect(bytes, isA<List<int>>());
      expect(bytes, isNotEmpty);
    });
  });

  group('ListToResponse', () {
    test('asJsonStream returns Stream of bytes', () {
      final list = ['a', 'b', 'c'];
      final stream = list.asJsonStream;

      expect(stream, isA<Stream<List<int>>>());
    });

    test('asJsonStream encodes correctly', () async {
      final list = [1, 2, 3];
      final stream = list.asJsonStream;

      final allBytes = <int>[];
      await for (final chunk in stream) {
        allBytes.addAll(chunk);
      }
      final decoded = jsonDecode(String.fromCharCodes(allBytes)) as List;
      expect(decoded, equals([1, 2, 3]));
    });
  });

  group('Uint8ListToResponse', () {
    test('asJsonStream returns Stream of Uint8List', () {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final stream = bytes.asJsonStream;

      expect(stream, isA<Stream<Uint8List>>());
    });
  });

  group('Uint8ListUtf8Encoder', () {
    test('convert transforms String to Uint8List', () {
      final encoder = const Uint8ListUtf8Encoder();
      final result = encoder.convert('hello');

      expect(result, isA<Uint8List>());
      expect(result, equals(utf8.encode('hello')));
    });

    test('startChunkedConversion returns converter', () {
      final encoder = const Uint8ListUtf8Encoder();
      final sink = encoder.startChunkedConversion(_FakeSink<Uint8List>());

      expect(sink, isA<Sink<String>>());
    });
  });
}

class _FakeSink<T> implements Sink<T> {
  @override
  void add(T data) {}

  @override
  void close() {}
}
