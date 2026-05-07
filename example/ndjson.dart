import 'package:coolson/coolson.dart';

class User {
  User(this.name, this.age);
  final String name;
  final int age;

  @override
  String toString() => 'User($name, $age)';
}

User fromJson(Map<String, dynamic> json) =>
    User(json['name'] as String, json['age'] as int);

void main() async {
  final records = [
    {'name': 'Alice', 'age': 30},
    {'name': 'Bob', 'age': 25},
    {'name': 'Charlie', 'age': 35},
  ];

  print('=== NDJSON Example ===\n');

  // Encode: List -> NDJSON stream
  print('1. Encode to NDJSON:');
  final encoder = records.asNdJsonStream;
  await for (final line in encoder) {
    print('  ${String.fromCharCodes(line)}');
  }

  // Decode: NDJSON string -> objects
  print('\n2. Decode string:');
  final ndjsonString = '{"name":"Alice","age":30}\n{"name":"Bob","age":25}';
  final decoder = NdJsonDecoder(fromJson);
  final users = decoder.convert(ndjsonString);
  print('  $users');

  // Decode: Stream each line
  print('\n3. Decode stream:');
  final lines = Stream.fromIterable([
    '{"name":"Alice","age":30}',
    '{"name":"Bob","age":25}',
  ]);
  final streamDecoder = NdJsonDecoder(fromJson);
  final stream = streamDecoder.decodeStream(lines);
  await for (final user in stream) {
    print('  $user');
  }

  print('\n✓ NDJSON working!');
}
