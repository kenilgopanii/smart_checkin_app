// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime dt) =>
      DateFormat(AppConstants.dateFormat).format(dt);

  static String formatTime(DateTime dt) =>
      DateFormat(AppConstants.timeFormat).format(dt);

  static String formatDateTime(DateTime dt) =>
      DateFormat(AppConstants.dateTimeFormat).format(dt);

  static String timeAgo(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return formatDate(dt);
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
