import 'dart:io';
import 'dart:typed_data';

/// The width and height of the PNG at [path], read from its IHDR header.
({int width, int height}) pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  const signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) throw FormatException('not a PNG', path);
  }
  final data = ByteData.sublistView(bytes);
  return (width: data.getUint32(16), height: data.getUint32(20));
}
