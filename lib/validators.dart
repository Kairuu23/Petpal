bool isValidEmail(String value) {
  final regex = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");
  return regex.hasMatch(value.trim());
}

bool isStrongPassword(String value) {
  if (value.length < 8) {
    return false;
  }
  final hasLetter = RegExp(r"[A-Za-z]").hasMatch(value);
  final hasNumber = RegExp(r"\d").hasMatch(value);
  return hasLetter && hasNumber;
}

String normalizeEmail(String value) {
  return value.trim().toLowerCase();
}
