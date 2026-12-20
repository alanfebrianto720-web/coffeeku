import 'package:coffeeku/models/product.dart';
import 'package:coffeeku/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const kopi = Product(id: 1, name: 'Americano', category: 'Kopi', price: 15000);

  test('total keranjang dihitung dari harga dan jumlah', () {
    final cart = CartProvider()
      ..add(kopi)
      ..add(kopi);

    expect(cart.count, 2);
    expect(cart.total, 30000);
  });

  test('item hilang saat jumlah dikurangi sampai nol', () {
    final cart = CartProvider()
      ..add(kopi)
      ..decrease(1);

    expect(cart.items, isEmpty);
  });

  test('Product bisa diubah ke Map dan kembali', () {
    final hasil = Product.fromMap(kopi.toMap());

    expect(hasil.name, kopi.name);
    expect(hasil.price, kopi.price);
  });
}