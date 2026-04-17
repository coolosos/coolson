# coolson

[![pub package](https://img.shields.io/pub/v/coolson.svg)](https://pub.dev/packages/coolson)
[![Dart SDK](https://img.shields.io/badge/Dart-3.10-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![CI](https://github.com/coolosos/coolson/actions/workflows/pr_validation.yaml/badge.svg)](https://github.com/coolosos/coolson/actions)

Stream-based JSON to Dart object decoder/encoder with optional JSON Schema validation.

## Why coolson?

Unlike `jsonDecode()` which requires loading the entire JSON into memory, coolson processes JSON as a stream:

- **Memory efficient** - No need to load entire JSON in memory
- **Low latency** - Process data as it arrives
- **Validation** - Integrated JSON Schema validation
- **Streaming** - Works with HTTP streams, files, WebSockets

## Install

```yaml
dependencies:
  coolson: ^1.0.0
  json_schema: ^5.2.2  # optional, for validation
```

## Usage

### Decoders

```dart
import 'package:coolson/coolson.dart';

class User {
  User(this.name, this.email);
  final String name;
  final String email;
}

User userFromJson(Map<String, dynamic> json) {
  return User(json['name'] as String, json['email'] as String);
}

// Single object
final decoder = SingleJsonDecoder(userFromJson);
final user = await decoder.convert(stream, utf8);

// List of objects
final listDecoder = ListJsonDecoder(userFromJson);
final users = await listDecoder.convert(stream, utf8);

// First element only
final firstDecoder = FirstJsonDecoder(userFromJson);
final firstUser = await firstDecoder.convert(stream, utf8);
```

### With JSON Schema validation

```dart
import 'package:json_schema/json_schema.dart';

final schema = JsonSchema.create({
  'type': 'object',
  'properties': {
    'name': {'type': 'string'},
    'age': {'type': 'integer'},
  },
});

final decoder = SingleJsonDecoder(userFromJson, schema: schema);
```

### Encoder

```dart
import 'package:coolson/coolson.dart';

final map = {'name': 'Alice', 'age': 30};
final stream = map.asJsonStream;  // Stream<List<int>>

// Or sync
final bytes = map.asJson;  // List<int>
```

## API

| Class | Description |
|-------|-------------|
| `SingleJsonDecoder<T>` | Decode single JSON object |
| `ListJsonDecoder<T>` | Decode JSON array |
| `FirstJsonDecoder<T>` | Decode first element of array |
| `MapToResponse` | Extension: `Map.asJsonStream` |
| `ListToResponse` | Extension: `List.asJsonStream` |
| `Uint8ListUtf8Encoder` | String to Uint8List |

## Examples

| Example | Description |
|---------|------------|
| [basic.dart](example/basic.dart) | Minimal usage |
| [all_decoders.dart](example/all_decoders.dart) | Single/List/First decoders |
| [encoder.dart](example/encoder.dart) | All encoder patterns |
| [http_controller.dart](example/http_controller.dart) | HTTP with schema validation |
| [json_response.dart](example/json_response.dart) | HTTP response pattern |

## Benchmark

```bash
dart run benchmark/stream_vs_batch.dart
```

See [BENCHMARK.md](BENCHMARK.md) for results.

## Real-world Usage

Used in [covenant-side/coouter](https://github.com/coolosos/covenant-side) for HTTP request/response handling.

## License

MIT