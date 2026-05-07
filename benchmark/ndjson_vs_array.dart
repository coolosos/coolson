import 'dart:convert';
import 'package:coolson/coolson.dart';

class Record {
  Record(this.id, this.name, this.value);
  final int id;
  final String name;
  final double value;
}

final jsonToRecord = (dynamic json) =>
    Record(json['id'] as int, json['name'] as String, json['value'] as double);

void main() async {
  final records = List.generate(
    1000,
    (i) => {'id': i, 'name': 'item_$i', 'value': i * 1.5},
  );

  print('=== Benchmark: JSON Array vs NDJSON (1000 records) ===\n');

  // 1. JSON Array standard
  var sw = Stopwatch()..start();
  final jsonArray = jsonEncode(records);
  final parsed = jsonDecode(jsonArray);
  (parsed as List).map(jsonToRecord).toList();
  sw.stop();
  print('JSON Array + map: ${sw.elapsedMicroseconds}μs');

  // 2. NDJSON encode only
  sw = Stopwatch()..start();
  final ndJsonLines = <String>[];
  for (final r in records) {
    ndJsonLines.add(jsonEncode(r));
  }
  sw.stop();
  print('NDJSON encode: ${sw.elapsedMicroseconds}μs');

  // 3. NDJSON stream encode (List -> stream)
  sw = Stopwatch()..start();
  await for (final _ in records.asNdJsonStream) {
    // Process each line
  }
  sw.stop();
  print('NDJSON stream encode: ${sw.elapsedMicroseconds}μs');

  // 4. NDJSON stream decode (one by one)
  final decoder = NdJsonDecoder(jsonToRecord);
  final lineStream = Stream.fromIterable(ndJsonLines);
  sw = Stopwatch()..start();
  await for (final _ in decoder.decodeNdJsonStream(lineStream)) {
    // Process each record
  }
  sw.stop();
  print('NDJSON stream decode: ${sw.elapsedMicroseconds}μs');

  print('\n✓ Benchmark complete');
}
