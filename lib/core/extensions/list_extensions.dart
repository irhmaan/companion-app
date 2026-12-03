extension ByteListExtensions on List<int> {
  String get hex => map(
    (b) => (b & 0xFF).toRadixString(16).padLeft(2, '0'),
  ).join(' ').toUpperCase();

  bool get isEmptyBytes => isEmpty;

  List<int> get unsignedBytes => map((b) => b & 0xFF).toList();
}
