/// Example: JSON Response encoding pattern
///
/// Used in covenant-side/coouter for HTTP responses.
/// Map.asJsonStream converts Map to JSON bytes stream.

import 'package:coolson/coolson.dart';

class ApiResponse {
  ApiResponse({required this.code, required this.message, this.data});
  final int code;
  final String message;
  final dynamic data;

  Map<String, dynamic> toMap() => {
    'code': code,
    'message': message,
    if (data != null) 'data': data,
  };
}

void main() async {
  print('=== JSON Response Pattern ===\n');

  // Pattern from covenant-side/coouter
  final response = ApiResponse(
    code: 0,
    message: 'Success',
    data: {'user': 'Alice', 'email': 'alice@example.com'},
  );

  final map = response.toMap();
  print('Response Map: $map\n');

  // Convert to JSON stream using coolson encoder
  final jsonStream = map.asJsonStream;

  // Collect bytes
  final allBytes = <int>[];
  await for (final chunk in jsonStream) {
    allBytes.addAll(chunk);
  }

  final json = String.fromCharCodes(allBytes);
  print('JSON Stream: $json');
  print('\n✓ Response encoded to JSON stream!');
}
