import 'package:coolson/coolson.dart';

class User {
  User(this.name, this.email);
  final String name;
  final String email;
}

User userFromJson(Map<String, dynamic> json) {
  return User(json['name'] as String, json['email'] as String);
}

void main() {
  final decoder = SingleJsonDecoder(userFromJson);

  // Input as Map - convert to stream directly
  final map = {'name': 'Alice', 'email': 'alice@example.com'};
  final jsonStream = map.asJsonStream;

  final user = decoder.convert(jsonStream);
  user.then((u) {
    print('Input Map: $map');
    print('Output User: ${u.name}, ${u.email}');
  });
}
