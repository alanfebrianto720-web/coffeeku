import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/db_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._db);

  final DbService _db;
  int? _userId;

  List<Product> products = [];
  bool loading = false;
  String? error;

  /// Dipanggil saat pengguna berganti (login, logout, atau ganti akun).
  void setUser(int? id) {
    if (id == _userId) return;
    _userId = id;
    products = [];
    error = null;
    loading = id != null;
    if (id != null) Future.microtask(load);
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _db.getProducts(userId);
      if (userId != _userId) return; // pengguna sudah berganti
      products = result;
    } catch (e) {
      error = 'Gagal memuat produk: $e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(Product product) async {
    final userId = _userId!;
    if (product.id == null) {
      await _db.insertProduct(userId, product);
    } else {
      await _db.updateProduct(userId, product);
    }
    await load();
  }

  Future<void> delete(int id) async {
    await _db.deleteProduct(_userId!, id);
    await load();
  }
}