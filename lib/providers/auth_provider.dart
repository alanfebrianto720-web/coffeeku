import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/db_service.dart';
import '../utils/password.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._db);

  final DbService _db;
  static const _key = 'user_id';

  User? user;
  bool initializing = true;

  /// Memulihkan sesi login terakhir saat aplikasi dibuka.
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_key);
      if (id != null) user = await _db.getUserById(id);
    } catch (_) {
      user = null;
    }
    initializing = false;
    notifyListeners();
  }

  /// Mengembalikan pesan galat, atau null jika berhasil.
  Future<String?> register(String name, String email, String password) async {
    final mail = email.trim().toLowerCase();
    try {
      if (await _db.getUserByEmail(mail) != null) {
        return 'Email sudah terdaftar';
      }
      final salt = makeSalt();
      final hash = hashPassword(password, salt);
      final id = await _db.insertUser(
        User(name: name.trim(), email: mail, passwordHash: hash, salt: salt),
      );
      await _db.seedProducts(id);
      await _start(User(
        id: id,
        name: name.trim(),
        email: mail,
        passwordHash: hash,
        salt: salt,
      ));
      return null;
    } catch (e) {
      return 'Gagal mendaftar: $e';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final found = await _db.getUserByEmail(email.trim().toLowerCase());
      if (found == null ||
          found.passwordHash != hashPassword(password, found.salt)) {
        return 'Email atau kata sandi salah';
      }
      await _start(found);
      return null;
    } catch (e) {
      return 'Gagal masuk: $e';
    }
  }

  Future<void> _start(User u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, u.id!);
    user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    user = null;
    notifyListeners();
  }
}