import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'uint8list_utf8_encoder.dart';

extension ListToResponse on List {
  Stream<List<int>> get asJsonStream {
    final jsonToBytesEncoder = const JsonEncoder().fuse(
      const Uint8ListUtf8Encoder(),
    );

    return jsonToBytesEncoder.bind(Stream.value(this));
  }
}

extension ListToNdJsonStream on List {
  Stream<Uint8List> get asNdJsonStream {
    final encoder = const JsonEncoder();
    final utf8 = const Utf8Encoder();

    return Stream.fromIterable(this).map((element) {
      final json = encoder.convert(element);
      final bytes = utf8.convert(json);
      final result = Uint8List(bytes.length + 1);
      result.setRange(0, bytes.length, bytes);
      result[bytes.length] = 10; // \n
      return result;
    });
  }
}
