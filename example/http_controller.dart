/// Example: HTTP Controller with JSON body using SingleJsonDecoder
///
/// This pattern is used in real applications like covenant-side/coouter
/// to handle HTTP request bodies with type safety.

import 'package:coolson/coolson.dart';

class User {
  User(this.name, this.email, this.age);
  final String name;
  final String email;
  final int age;

  @override
  String toString() => 'User(name: $name, email: $email, age: $age)';
}

User createUserFromJson(Map<String, dynamic> json) {
  return User(
    json['name'] as String,
    json['email'] as String,
    json['age'] as int,
  );
}

class UserRequestSchema {
  static final schema = JsonSchema.create({
    'type': 'object',
    'required': ['name', 'email'],
    'properties': {
      'name': {'type': 'string'},
      'email': {'type': 'string', 'format': 'email'},
      'age': {'type': 'integer', 'minimum': 18},
    },
  });
}

void main() async {
  print('=== SingleJsonDecoder with Schema Validation ===\n');

  final decoder = SingleJsonDecoder(
    createUserFromJson,
    schema: UserRequestSchema.schema,
  );

  // Input as Map - convert to stream directly
  final validMap = {'name': 'Alice', 'email': 'alice@example.com', 'age': 25};

  print('Input Map (valid): $validMap\n');

  final user = await decoder.convert(validMap.asJsonStream);

  print('Output: $user');
  print('✓ Valid request parsed successfully\n');

  // Test with invalid data
  final invalidMap = {'name': 'Bob', 'email': 'not-an-email'};

  print('Input Map (invalid): $invalidMap\n');

  try {
    await decoder.convert(invalidMap.asJsonStream);
  } on SchemaValidationException catch (e) {
    print('Error caught: ${e.message}');
    print('✓ Schema validation working!');
  }
}
