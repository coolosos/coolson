import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:coolson/coolson.dart';
import 'package:test/test.dart';

class TestUser {
  TestUser(this.name, this.age);
  final String name;
  final int age;
}

TestUser fromJson(Map<String, dynamic> json) {
  return TestUser(json['name'] as String, json['age'] as int);
}

void main() {
  group('JsonDtoConverter', () {
    test('convert handles Map input', () {
      final converter = JsonDtoConverter<TestUser>(fromJson: fromJson);
      final input = {'name': 'Alice', 'age': 30};

      final result = converter.convert(input);

      expect(result.length, equals(1));
      expect(result.first.name, equals('Alice'));
      expect(result.first.age, equals(30));
    });

    test('convert handles List input', () {
      final converter = JsonDtoConverter<TestUser>(fromJson: fromJson);
      final input = [
        {'name': 'Alice', 'age': 30},
        {'name': 'Bob', 'age': 25},
      ];

      final result = converter.convert(input);

      expect(result.length, equals(2));
      expect(result.first.name, equals('Alice'));
    });

    test('convert throws on invalid input', () {
      final converter = JsonDtoConverter<TestUser>(fromJson: fromJson);
      final input = 'invalid';

      expect(
        () => converter.convert(input),
        throwsA(isA<BadConversionException>()),
      );
    });
  });

  group('JsonStreamDecoder', () {
    test('decodeStream without schema', () async {
      final decoder = SingleJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(jsonEncode({'name': 'Alice', 'age': 30})),
      );

      final result = decoder.convert(inputStream);

      expect((await result).name, equals('Alice'));
    });

    test('decodeStream with valid schema', () async {
      final schema = JsonSchema.create({
        'type': 'object',
        'properties': {
          'name': {'type': 'string'},
          'age': {'type': 'integer'},
        },
      });
      final decoder = SingleJsonDecoder(fromJson, schema: schema);
      final inputStream = Stream.value(
        utf8.encode(jsonEncode({'name': 'Alice', 'age': 30})),
      );

      final result = decoder.convert(inputStream);

      expect((await result).name, equals('Alice'));
    });

    test('decodeStream with invalid schema', () async {
      final schema = JsonSchema.create({
        'type': 'object',
        'properties': {
          'name': {'type': 'string'},
          'age': {'type': 'integer'},
        },
      });
      final decoder = SingleJsonDecoder(fromJson, schema: schema);
      final inputStream = Stream.value(
        utf8.encode(jsonEncode({'name': 'Alice', 'age': 'not-a-number'})),
      );

      final result = decoder.convert(inputStream);

      expect(
        () async => await result,
        throwsA(isA<SchemaValidationException>()),
      );
    });

    test('decodeStream with Map data', () async {
      final decoder = SingleJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(jsonEncode({'name': 'Bob', 'age': 25})),
      );

      final result = decoder.convert(inputStream);

      expect((await result).name, equals('Bob'));
    });

    test('decodeStream with List data', () async {
      final decoder = ListJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(
          jsonEncode([
            {'name': 'Alice', 'age': 30},
            {'name': 'Bob', 'age': 25},
          ]),
        ),
      );

      final result = decoder.convert(inputStream);

      expect((await result).length, equals(2));
    });

    test('decodeIterable handles Uint8List', () {
      final decoder = SingleJsonDecoder(fromJson);
      final bytes = Uint8List.fromList(
        utf8.encode(jsonEncode({'name': 'Charlie', 'age': 35})),
      );

      final result = decoder.decodeIterable(bytes);

      expect(result.length, equals(1));
      expect(result.first.name, equals('Charlie'));
    });

    test('decodeIterable handles List input', () {
      final decoder = ListJsonDecoder(fromJson);
      final bytes = Uint8List.fromList(
        utf8.encode(
          jsonEncode([
            {'name': 'Alice', 'age': 30},
            {'name': 'Bob', 'age': 25},
          ]),
        ),
      );

      final result = decoder.decodeIterable(bytes);

      expect(result.length, equals(2));
    });
  });

  group('SingleJsonDecoder', () {
    test('convert returns single object', () async {
      final decoder = SingleJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(jsonEncode({'name': 'Alice', 'age': 30})),
      );

      final result = decoder.convert(inputStream);

      expect((await result).name, equals('Alice'));
      expect((await result).age, equals(30));
    });
  });

  group('ListJsonDecoder', () {
    test('convert returns list of objects', () async {
      final decoder = ListJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(
          jsonEncode([
            {'name': 'Alice', 'age': 30},
            {'name': 'Bob', 'age': 25},
          ]),
        ),
      );

      final result = decoder.convert(inputStream);

      expect((await result).length, equals(2));
      expect((await result)[0].name, equals('Alice'));
      expect((await result)[1].name, equals('Bob'));
    });
  });

  group('FirstJsonDecoder', () {
    test('convert returns first object', () async {
      final decoder = FirstJsonDecoder(fromJson);
      final inputStream = Stream.value(
        utf8.encode(
          jsonEncode([
            {'name': 'Alice', 'age': 30},
            {'name': 'Bob', 'age': 25},
          ]),
        ),
      );

      final result = decoder.convert(inputStream);

      expect((await result).name, equals('Alice'));
    });
  });
}
