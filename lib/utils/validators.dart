String? validateEmail(String? v) {
  final text = (v ?? '').trim();
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
    return 'Email tidak valid';
  }
  return null;
}

String? validatePassword(String? v) =>
    (v == null || v.length < 6) ? 'Kata sandi minimal 6 karakter' : null;