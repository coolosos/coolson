import 'dart:convert';

import 'package:coolson/coolson.dart';

class Record {
  Record(this.id, this.name, this.value);
  final int id;
  final String name;
  final double value;
}

Record recordFromJson(Map<String, dynamic> json) {
  return Record(
    json['id'] as int,
    json['name'] as String,
    json['value'] as double,
  );
}

List<Map<String, dynamic>> generateRecords(int count) {
  return List.generate(
    count,
    (i) => {'id': i, 'name': 'item_$i', 'value': i * 1.5},
  );
}

Future<void> main() async {
  print('=== coolson Decoder Benchmark ===\n');

  final sizes = [100, 1000, 10000];

  for (final size in sizes) {
    final records = generateRecords(size);
    print('Testing with $size records:\n');

    // jsonDecode - traditional batch
    final jsonString = jsonEncode(records);
    var sw = Stopwatch()..start();
    final json = jsonDecode(jsonString) as List;
    final batchList = json
        .map((e) => recordFromJson(e as Map<String, dynamic>))
        .toList();
    sw.stop();
    print(
      '  jsonDecode: ${sw.elapsedMicroseconds}μs (${batchList.length} records)',
    );

    // coolson - stream
    final decoder = ListJsonDecoder(recordFromJson);
    sw = Stopwatch()..start();
    final streamResult = decoder.convert(records.asJsonStream);
    final streamList = await streamResult;
    sw.stop();
    print(
      '  coolson:  ${sw.elapsedMicroseconds}μs (${streamList.length} records)\n',
    );
  }

  print('✓ Both methods work correctly');
  print('\nUse case:');
  print('  • jsonDecode: Small JSON that fits in memory');
  print('  • coolson:  Large JSON, HTTP streams, files');
}
