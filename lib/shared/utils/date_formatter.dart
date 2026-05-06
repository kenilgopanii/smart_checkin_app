// lib/shared/utils/date_formatter.dart
//
// PURPOSE: Global date/time helpers. All screens format dates
// through here — no scattered DateFormat() calls in UI code.

import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class DateFormatter {
  DateFormatter._();

  static String date(DateTime dt) =>
      DateFormat(AppConstants.dateFormat).format(dt);

  static String time(DateTime dt) =>
      DateFormat(AppConstants.timeFormat).format(dt);

  static String dateTime(DateTime dt) =>
      DateFormat(AppConstants.dateTimeFormat).format(dt);

  static String relative(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return date(dt);
  }
}
