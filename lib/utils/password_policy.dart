import 'dart:convert';

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Enter a password';
  }
  if (value.length < 12) {
    return 'Use at least 12 characters';
  }
  if (utf8.encode(value).length > 72) {
    return 'Password must be 72 bytes or fewer';
  }
  return null;
}
