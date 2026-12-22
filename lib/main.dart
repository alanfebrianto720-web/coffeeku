import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/page_transition.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/sale_provider.dart';
import 'screens/auth_gate.dart';
import 'services/db_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = DbService();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(db)..init()),
        // Provider data mengikuti pengguna yang sedang login.
        ChangeNotifierProxyProvider<AuthProvider, ProductProvider>(
          create: (_) => ProductProvider(db),
          update: (_, auth, p) =>
              (p ?? ProductProvider(db))..setUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SaleProvider>(
          create: (_) => SaleProvider(db),
          update: (_, auth, s) =>
              (s ?? SaleProvider(db))..setUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, c) =>
              (c ?? CartProvider())..setUser(auth.user?.id),
        ),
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
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: DropDownPageTransitionsBuilder(),
      TargetPlatform.iOS: DropDownPageTransitionsBuilder(),
      TargetPlatform.windows: DropDownPageTransitionsBuilder(),
      TargetPlatform.macOS: DropDownPageTransitionsBuilder(),
      TargetPlatform.linux: DropDownPageTransitionsBuilder(),
    },
  ),
),
      home: const AuthGate(),
    );
  }
}