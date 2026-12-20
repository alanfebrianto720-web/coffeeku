import 'product.dart';

class CartItem {
  final Product product;
  final int qty;

  const CartItem({required this.product, this.qty = 1});

  int get subtotal => product.price * qty;
}