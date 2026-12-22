import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  int? _userId;
  // Kunci Map adalah id produk.
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  int get count => _items.values.fold(0, (sum, i) => sum + i.qty);
  int get total => _items.values.fold(0, (sum, i) => sum + i.subtotal);

  /// Keranjang dikosongkan saat pengguna berganti.
  void setUser(int? id) {
    if (id == _userId) return;
    _userId = id;
    _items.clear();
  }

  void add(Product product) {
    final qty = _items[product.id]?.qty ?? 0;
    _items[product.id!] = CartItem(product: product, qty: qty + 1);
    notifyListeners();
  }

  void decrease(int id) {
    final item = _items[id];
    if (item == null) return;
    if (item.qty <= 1) {
      _items.remove(id);
    } else {
      _items[id] = CartItem(product: item.product, qty: item.qty - 1);
    }
    notifyListeners();
  }

  /// Dipanggil setelah produk diedit agar harga di keranjang ikut baru.
  void refresh(Product product) {
    final item = _items[product.id];
    if (item == null) return;
    _items[product.id!] = CartItem(product: product, qty: item.qty);
    notifyListeners();
  }

  void remove(int id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}