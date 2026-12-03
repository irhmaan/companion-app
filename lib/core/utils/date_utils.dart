abstract final class AppDateUtils {
  static int toUnixSeconds(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  static DateTime fromUnixSeconds(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000, isUtc: true);
  }

  static int toUnixMilliseconds(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch;
  }
}
