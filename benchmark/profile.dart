import 'dart:convert';

import 'package:coolson/coolson.dart';

class Record {
  Record(this.id, this.name, this.value);
  final int id;
  final String name;
  final double value;
}

Record recordFromJson(json) {
  return Record(
    json['id'] as int,
    json['name'] as String,
    json['value'] as double,
  );
}

void main() {
  // Generate test data
  final records = List.generate(
    10000,
    (i) => {'id': i, 'name': 'item_$i', 'value': i * 1.5},
  );

  var sw = Stopwatch()..start();
  final jsonString = jsonEncode(records);
  final parsed = jsonDecode(jsonString);
  final list = (parsed as List).map((e) => recordFromJson(e)).toList();
  print(list.length);
  sw.stop();
  print('jsonEncode+Decode+map: ${sw.elapsedMicroseconds}μs');

  // coolson with stream
  final decoder = ListJsonDecoder(recordFromJson);
  sw = Stopwatch()..start();
  decoder.convert(records.asJsonStream).then((list) {
    print(list.length);
    sw.stop();
    print('coolson stream: ${sw.elapsedMicroseconds}μs');
  });
}
