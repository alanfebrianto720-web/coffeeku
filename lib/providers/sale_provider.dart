import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/sale.dart';
import '../services/db_service.dart';

class SaleProvider extends ChangeNotifier {
  SaleProvider(this._db);

  final DbService _db;

  List<Sale> sales = [];
  bool loading = false;
  String? error;

  List<Sale> get today {
    final now = DateTime.now();
    return sales
        .where((s) =>
            s.date.year == now.year &&
            s.date.month == now.month &&
            s.date.day == now.day)
        .toList();
  }

  int get todayTotal => today.fold(0, (sum, s) => sum + s.total);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      sales = await _db.getSales();
    } catch (e) {
      error = 'Gagal memuat riwayat: $e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> checkout(List<CartItem> items, int total, int paid) async {
    final sale = Sale(date: DateTime.now(), total: total, paid: paid);
    await _db.insertSale(sale, items);
    await load();
  }

  Future<List<SaleItem>> itemsOf(int saleId) => _db.getSaleItems(saleId);
}