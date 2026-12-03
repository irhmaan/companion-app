import 'dart:convert';
import 'dart:typed_data';

abstract final class ByteUtils {
  /// Convert byte list into hexadecimal representation.
  static String toHex(List<int> bytes) {
    return bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join(' ')
        .toUpperCase();
  }

  /// Convert byte list into ASCII.
  static String toAscii(List<int> bytes) {
    // return String.fromCharCodes(bytes.map((b) => b & 0xFF));
    return utf8.decode(bytes);
  }

  /// Convert byte list into UTF-8.
  static String toUtf8(List<int> bytes) {
    return String.fromCharCodes(bytes);
  }

  /// Convert hexadecimal string into bytes.
  static List<int> fromHex(String hex) {
    final cleaned = hex.replaceAll(RegExp(r'[\s:-]'), '');

    if (cleaned.length.isOdd || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(cleaned)) {
      throw FormatException('Invalid hexadecimal string');
    }

    return List.generate(
      cleaned.length ~/ 2,
      (i) => int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16),
    );
  }

  /// Read unsigned 16-bit little-endian integer.
  static int readUint16LE(List<int> bytes, int offset) {
    _checkRange(bytes, offset, 2);

    return (bytes[offset] & 0xFF) | ((bytes[offset + 1] & 0xFF) << 8);
  }

  /// Read unsigned 16-bit big-endian integer.
  static int readUint16BE(List<int> bytes, int offset) {
    _checkRange(bytes, offset, 2);

    return ((bytes[offset] & 0xFF) << 8) | (bytes[offset + 1] & 0xFF);
  }

  /// Read signed 16-bit little-endian integer.
  static int readInt16LE(List<int> bytes, int offset) {
    final value = readUint16LE(bytes, offset);

    return value >= 0x8000 ? value - 0x10000 : value;
  }

  /// Read unsigned 32-bit little-endian integer.
  static int readUint32LE(List<int> bytes, int offset) {
    _checkRange(bytes, offset, 4);

    return (bytes[offset] & 0xFF) |
        ((bytes[offset + 1] & 0xFF) << 8) |
        ((bytes[offset + 2] & 0xFF) << 16) |
        ((bytes[offset + 3] & 0xFF) << 24);
  }

  /// Convert four bytes to float32.
  static double readFloat32LE(List<int> bytes, int offset) {
    _checkRange(bytes, offset, 4);

    final buffer = Uint8List.fromList(bytes.map((b) => b & 0xFF).toList());

    return ByteData.sublistView(buffer).getFloat32(offset, Endian.little);
  }

  static void _checkRange(List<int> bytes, int offset, int length) {
    if (offset < 0 || offset + length > bytes.length) {
      throw RangeError('Invalid byte range');
    }
  }
}
