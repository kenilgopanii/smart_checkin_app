// lib/shared/utils/validators.dart
//
// PURPOSE: Reusable form validators used across all feature screens.
// Centralised so that validation rules are consistent app-wide.

class Validators {
  Validators._();

  static String? required(String? value, {String field = 'Field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return null; // optional
    if (value.length < 10) return 'Enter a valid phone number';
    return null;
  }

  static String? capacity(String? value) {
    if (value == null || value.isEmpty) return 'Capacity is required';
    final n = int.tryParse(value);
    if (n == null || n < 1) return 'Capacity must be a positive number';
    if (n > 100000) return 'Capacity seems too large';
    return null;
  }

  static String? studentId(String? value) {
    if (value == null || value.trim().isEmpty) return 'Student/Employee ID required';
    if (value.trim().length < 3) return 'ID too short';
    return null;
  }
}
