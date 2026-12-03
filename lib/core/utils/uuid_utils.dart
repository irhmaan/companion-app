abstract final class UuidUtils {
  static String normalize(String uuid) {
    return uuid.trim().replaceAll('-', '').toLowerCase();
  }

  static bool equals(String a, String b) {
    return normalize(a) == normalize(b);
  }

  static bool isValid(String uuid) {
    final normalized = uuid.replaceAll('-', '');

    return RegExp(
      r'^[0-9a-fA-F]{4}$|^[0-9a-fA-F]{8}$|^[0-9a-fA-F]{32}$',
    ).hasMatch(normalized);
  }
}
