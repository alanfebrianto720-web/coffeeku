import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salt acak agar dua pengguna dengan kata sandi sama punya hash berbeda.
String makeSalt() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return base64UrlEncode(bytes);
}

String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt$password')).toString();