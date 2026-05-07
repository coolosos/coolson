import 'dart:convert';
import 'dart:typed_data';
import 'package:coolson/coolson.dart';

class Record {
  Record(this.id, this.name, this.value);
  final int id;
  final String name;
  final double value;
}

Record fromJson(json) {
  return Record(
    json['id'] as int,
    json['name'] as String,
    json['value'] as double,
  );
}

void main() {
  final records = List.generate(
    10000,
    (i) => {'id': i, 'name': 'item_$i', 'value': i * 1.5},
  );

  print('=== Benchmark Comparison ===\n');

  // Method 1: jsonDecode (traditional)
  var sw = Stopwatch()..start();
  final jsonString = jsonEncode(records);
  final parsed = jsonDecode(jsonString);
  (parsed as List).map(fromJson).toList();
  sw.stop();
  print('jsonDecode + map: ${sw.elapsedMicroseconds}μs');

  // Method 2: JsonDtoConverter.convert (SYNC!)
  final converter = JsonDtoConverter(fromJson: fromJson);
  sw = Stopwatch()..start();
  converter.convert(parsed);
  sw.stop();
  print('JsonDtoConverter.convert: ${sw.elapsedMicroseconds}μs');

  // Method 3: decodeIterable (sync from decoder)
  final decoder = ListJsonDecoder(fromJson);
  final jsonBytes = Uint8List.fromList(utf8.encode(jsonString));
  sw = Stopwatch()..start();
  decoder.decodeIterable(jsonBytes);
  sw.stop();
  print('decodeIterable: ${sw.elapsedMicroseconds}μs');

  // Method 4: Stream decoder (async)
  final streamDecoder = ListJsonDecoder(fromJson);
  sw = Stopwatch()..start();
  streamDecoder.convert(records.asJsonStream).then((_) {
    sw.stop();
    print('Stream decoder: ${sw.elapsedMicroseconds}μs');
    print('\n✓ Benchmark complete');
  });
}
