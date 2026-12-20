import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/sale.dart';

class DbService {
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'coffeeku.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        total INTEGER NOT NULL,
        paid INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE sale_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        qty INTEGER NOT NULL
      )''');

    // Menu contoh saat aplikasi pertama kali dipasang.
    const samples = [
      Product(name: 'Americano', category: 'Kopi', price: 15000),
      Product(name: 'Kopi Susu Gula Aren', category: 'Kopi', price: 18000),
      Product(name: 'Cokelat', category: 'Non-Kopi', price: 17000),
      Product(name: 'Roti Bakar', category: 'Makanan', price: 12000),
    ];
    for (final p in samples) {
      await db.insert('products', p.toMap());
    }
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'name');
    return rows.map(Product.fromMap).toList();
  }

  Future<void> insertProduct(Product product) async {
    final db = await database;
    await db.insert('products', product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    await db.update('products', product.toMap(),
        where: 'id = ?', whereArgs: [product.id]);
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// Transaksi database: nota dan itemnya tersimpan semua atau tidak sama sekali.
  Future<void> insertSale(Sale sale, List<CartItem> items) async {
    final db = await database;
    await db.transaction((txn) async {
      final saleId = await txn.insert('sales', sale.toMap());
      for (final item in items) {
        final row = SaleItem(
          name: item.product.name,
          price: item.product.price,
          qty: item.qty,
        );
        await txn.insert('sale_items', row.toMap(saleId));
      }
    });
  }

  Future<List<Sale>> getSales() async {
    final db = await database;
    final rows = await db.query('sales', orderBy: 'date DESC');
    return rows.map(Sale.fromMap).toList();
  }

  Future<List<SaleItem>> getSaleItems(int saleId) async {
    final db = await database;
    final rows = await db
        .query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
    return rows.map(SaleItem.fromMap).toList();
  }
}