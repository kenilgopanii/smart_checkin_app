// lib/shared/extensions/string_extensions.dart
//
// PURPOSE: Extension methods on String to keep UI code
// readable without verbose helper calls.

extension StringExtensions on String {
  /// 'john doe' → 'John Doe'
  String get toTitleCase {
    return split(' ')
        .map((word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  /// Checks if string looks like an email
  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);

  /// Truncate with ellipsis: 'Hello World' (maxLen=7) → 'Hello W…'
  String truncate(int maxLen) =>
      length <= maxLen ? this : '${substring(0, maxLen)}…';

  /// 'QR' → 'Qr', used for displaying method names
  String get toReadableMethod =>
      isEmpty ? '' : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
}

extension NullableStringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
}
