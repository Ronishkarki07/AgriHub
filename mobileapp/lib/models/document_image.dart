import 'dart:typed_data';

class DocumentImage {
  final String name;
  final Uint8List bytes;

  const DocumentImage(this.name, this.bytes);
}
