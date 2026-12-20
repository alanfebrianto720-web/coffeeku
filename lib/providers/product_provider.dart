import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/db_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._db);

  final DbService _db;

  List<Product> products = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      products = await _db.getProducts();
    } catch (e) {
      error = 'Gagal memuat produk: $e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(Product product) async {
    if (product.id == null) {
      await _db.insertProduct(product);
    } else {
      await _db.updateProduct(product);
    }
    await load();
  }

  Future<void> delete(int id) async {
    await _db.deleteProduct(id);
    await load();
  }
}