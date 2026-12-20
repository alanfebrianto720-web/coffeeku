const categories = ['Kopi', 'Non-Kopi', 'Makanan'];

class Product {
  final int? id;
  final String name;
  final String category;
  final int price;

  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
      };

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as int?,
        name: map['name'] as String,
        category: map['category'] as String,
        price: map['price'] as int,
      );
}