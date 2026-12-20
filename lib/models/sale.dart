class Sale {
  final int? id;
  final DateTime date;
  final int total;
  final int paid;

  const Sale({
    this.id,
    required this.date,
    required this.total,
    required this.paid,
  });

  int get change => paid - total;

  Map<String, Object?> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'total': total,
        'paid': paid,
      };

  factory Sale.fromMap(Map<String, Object?> map) => Sale(
        id: map['id'] as int?,
        date: DateTime.parse(map['date'] as String),
        total: map['total'] as int,
        paid: map['paid'] as int,
      );
}

/// Nama dan harga disalin, agar riwayat tidak berubah saat produk diedit.
class SaleItem {
  final String name;
  final int price;
  final int qty;

  const SaleItem({required this.name, required this.price, required this.qty});

  int get subtotal => price * qty;

  Map<String, Object?> toMap(int saleId) => {
        'sale_id': saleId,
        'name': name,
        'price': price,
        'qty': qty,
      };

  factory SaleItem.fromMap(Map<String, Object?> map) => SaleItem(
        name: map['name'] as String,
        price: map['price'] as int,
        qty: map['qty'] as int,
      );
}