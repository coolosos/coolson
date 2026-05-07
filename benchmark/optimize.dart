import 'dart:convert';
import 'dart:typed_data';
import 'package:coolson/coolson.dart';

class Record {
  Record(this.id, this.name, this.value);
  final int id;
  final String name;
  final double value;
}

Record fromJson(json) =>
    Record(json['id'] as int, json['name'] as String, json['value'] as double);

void main() {
  final records = List.generate(
    10000,
    (i) => {'id': i, 'name': 'item_$i', 'value': i * 1.5},
  );
  final jsonString = jsonEncode(records);

  print('=== Optimizing decodeIterable ===\n');

  // Current: using .fuse()
  var decoder = ListJsonDecoder(fromJson);
  var bytes = Uint8List.fromList(utf8.encode(jsonString));
  var sw = Stopwatch()..start();
  decoder.decodeIterable(bytes).toList();
  sw.stop();
  print('Current: ${sw.elapsedMicroseconds}μs');

  // Alternative 1: direct jsonDecode + convert
  sw = Stopwatch()..start();
  final parsed = jsonDecode(jsonString);
  (parsed as List).map((e) => fromJson(e)).toList();
  sw.stop();
  print('Direct: ${sw.elapsedMicroseconds}μs');

  // Alternative 2: using converter directly
  final converter = JsonDtoConverter(fromJson: fromJson);
  sw = Stopwatch()..start();
  converter.convert(parsed).toList();
  sw.stop();
  print('Via converter: ${sw.elapsedMicroseconds}μs');
}
