/// Example: Map/List to JSON encoding
///
/// coolson provides extensions on Map, List, and Uint8List
/// to convert to JSON bytes stream.

import 'dart:async';
import 'package:coolson/coolson.dart';

void main() async {
  print('=== Encoder Examples ===\n');

  // 1. Map.asJsonStream - Map to JSON stream
  print('1. Map.asJsonStream:');
  final map = {'name': 'Alice', 'age': 30, 'active': true};
  var stream = map.asJsonStream;

  var bytes = await _collect(stream);
  print('   Input: $map');
  print('   Output: ${String.fromCharCodes(bytes)}\n');

  // 2. Map.asJson - single conversion
  print('2. Map.asJson:');
  final mapJson = map.asJson;
  print('   Input: $map');
  print('   Output: ${String.fromCharCodes(mapJson)}\n');

  // 3. List.asJsonStream - List to JSON stream
  print('3. List.asJsonStream:');
  final list = [
    {'id': 1, 'name': 'Alice'},
    {'id': 2, 'name': 'Bob'},
  ];
  stream = list.asJsonStream;
  bytes = await _collect(stream);
  print('   Input: $list');
  print('   Output: ${String.fromCharCodes(bytes)}\n');

  // 4. Uint8List.asJsonStream - re-encode bytes as JSON
  print('4. Uint8List.asJsonStream:');
  final bytesList = [1, 2, 3];
  stream = bytesList.asJsonStream;
  bytes = await _collect(stream);
  print('   Input: $bytesList');
  print('   Output: ${String.fromCharCodes(bytes)}\n');

  // 5. Uint8ListUtf8Encoder - standalone encoder
  print('5. Uint8ListUtf8Encoder:');
  final encoder = const Uint8ListUtf8Encoder();
  final result = encoder.convert('Hello World');
  print('   Input: "Hello World"');
  print('   Output: $result\n');

  print('✓ All encoders working!');
}

Future<List<int>> _collect(Stream<List<int>> stream) async {
  final result = <int>[];
  await for (final chunk in stream) {
    result.addAll(chunk);
  }
  return result;
}
