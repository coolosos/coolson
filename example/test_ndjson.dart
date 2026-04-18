import 'package:coolson/coolson.dart';

void main() async {
  final records = [
    {'name': 'Alice'},
    {'name': 'Bob'},
  ];

  print('Raw bytes:');
  await for (final line in records.asNdJsonStream) {
    print('  ${line.length} bytes: $line');
  }
}
