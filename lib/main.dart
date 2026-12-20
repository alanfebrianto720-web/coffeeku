import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/sale_provider.dart';
import 'screens/home_screen.dart';
import 'services/db_service.dart';

void main() {
  final db = DbService();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider(db)..load()),
        ChangeNotifierProvider(create: (_) => SaleProvider(db)..load()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const CoffeeKuApp(),
    ),
  );
}

class CoffeeKuApp extends StatelessWidget {
  const CoffeeKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CoffeeKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6F4E37)),
      ),
      home: const HomeScreen(),
    );
  }
}