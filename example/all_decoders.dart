import 'package:coolson/coolson.dart';

class User {
  User(this.name, this.email);
  final String name;
  final String email;

  @override
  String toString() => 'User($name, $email)';
}

User userFromJson(Map<String, dynamic> json) {
  return User(json['name'] as String, json['email'] as String);
}

void main() async {
  print('=== Coolson Decoders ===\n');

  // 1. SingleJsonDecoder - Map input
  print('1. SingleJsonDecoder:');
  final singleDecoder = SingleJsonDecoder(userFromJson);
  final singleMap = {'name': 'Alice', 'email': 'alice@example.com'};
  final single = await singleDecoder.convert(singleMap.asJsonStream);
  print('   Input Map: $singleMap');
  print('   Output: $single\n');

  // 2. ListJsonDecoder - List input
  print('2. ListJsonDecoder:');
  final listDecoder = ListJsonDecoder(userFromJson);
  final listMap = [
    {'name': 'Alice', 'email': 'alice@example.com'},
    {'name': 'Bob', 'email': 'bob@example.com'},
  ];
  final list = await listDecoder.convert(listMap.asJsonStream);
  print('   Input List: $listMap');
  print('   Output: $list\n');

  // 3. FirstJsonDecoder - first element
  print('3. FirstJsonDecoder:');
  final firstDecoder = FirstJsonDecoder(userFromJson);
  final first = await firstDecoder.convert(listMap.asJsonStream);
  print('   Input List: $listMap');
  print('   Output: $first\n');

  // 4. JsonStreamDecoder (base class)
  print('4. JsonStreamDecoder (base - custom):');
  print('   Base class - use Single/List/First instead');
  print('   Or extend for custom behavior\n');

  print('✓ All decoders working!');
}
