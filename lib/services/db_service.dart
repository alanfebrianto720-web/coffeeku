import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/user.dart';

class DbService {
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'coffeeku.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _create,
      onUpgrade: _upgrade,
    );
  }

  static const _usersSql = '''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL
    )''';

  Future<void> _create(Database db, int version) async {
    await db.execute(_usersSql);
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 0,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 0,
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
  }

  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(_usersSql);
      await db.execute(
          'ALTER TABLE products ADD COLUMN user_id INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE sales ADD COLUMN user_id INTEGER NOT NULL DEFAULT 0');
    }
  }

  // ---------- Pengguna ----------

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query('users',
        where: 'email = ?', whereArgs: [email], limit: 1);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final rows =
        await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  /// Menu contoh untuk akun yang baru dibuat.
  Future<void> seedProducts(int userId) async {
    const samples = [
      Product(name: 'Americano', category: 'Kopi', price: 15000),
      Product(name: 'Kopi Susu Gula Aren', category: 'Kopi', price: 18000),
      Product(name: 'Cokelat', category: 'Non-Kopi', price: 17000),
      Product(name: 'Roti Bakar', category: 'Makanan', price: 12000),
    ];
    for (final p in samples) {
      await insertProduct(userId, p);
    }
  }

  // ---------- Produk (per pengguna) ----------

  Future<List<Product>> getProducts(int userId) async {
    final db = await database;
    final rows = await db.query('products',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'name');
    return rows.map(Product.fromMap).toList();
  }

  Future<void> insertProduct(int userId, Product product) async {
    final db = await database;
    await db.insert('products', {...product.toMap(), 'user_id': userId});
  }

  Future<void> updateProduct(int userId, Product product) async {
    final db = await database;
    await db.update('products', product.toMap(),
        where: 'id = ? AND user_id = ?', whereArgs: [product.id, userId]);
  }

  Future<void> deleteProduct(int userId, int id) async {
    final db = await database;
    await db.delete('products',
        where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
  }

  // ---------- Transaksi (per pengguna) ----------

  /// Transaksi database: nota dan itemnya tersimpan semua atau tidak sama sekali.
  Future<void> insertSale(
      int userId, Sale sale, List<CartItem> items) async {
    final db = await database;
    await db.transaction((txn) async {
      final saleId =
          await txn.insert('sales', {...sale.toMap(), 'user_id': userId});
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

  Future<List<Sale>> getSales(int userId) async {
    final db = await database;
    final rows = await db.query('sales',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'date DESC');
    return rows.map(Sale.fromMap).toList();
  }

  Future<List<SaleItem>> getSaleItems(int saleId) async {
    final db = await database;
    final rows = await db
        .query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
    return rows.map(SaleItem.fromMap).toList();
  }
}