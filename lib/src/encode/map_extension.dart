import 'dart:async';
import 'dart:convert';
import 'uint8list_utf8_encoder.dart';

extension MapToResponse on Map<String, dynamic> {
  Stream<List<int>> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }

  List<int> get asJson {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.convert(this);
  }
}
