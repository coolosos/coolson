import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'uint8list_utf8_encoder.dart';

extension Uint8ListToResponse on Uint8List {
  Stream<Uint8List> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }
}
