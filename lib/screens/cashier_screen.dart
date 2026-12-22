import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../utils/format.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/state_view.dart';
import 'cart_screen.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  String _query = '';
  String _category = 'Semua';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();
    final list = provider.products.where((p) {
      final matchName = p.name.toLowerCase().contains(_query.toLowerCase());
      final matchCategory = _category == 'Semua' || p.category == _category;
      return matchName && matchCategory;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Logo memanjang
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Image.asset(
                'assets/logo-horizontal.png',
                fit: BoxFit.fitWidth,
              ),
            ),
            // Pencarian
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextFormField(
                initialValue: _query,
                decoration: const InputDecoration(
                  hintText: 'Cari menu',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            // Filter kategori
            Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final c in ['Semua', ...categories])
                    ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
            ),
            // Daftar menu
            Expanded(
              child: StateView(
                loading: provider.loading,
                error: provider.error,
                isEmpty: list.isEmpty,
                emptyText: 'Menu tidak ditemukan',
                onRetry: provider.load,
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return FadeSlideIn(
                      index: i,
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text(p.name),
                          subtitle: Text('${p.category} · ${rupiah(p.price)}'),
                          trailing: const Icon(Icons.add_shopping_cart),
                          onTap: () => context.read<CartProvider>().add(p),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Tombol keranjang: naik dan turun halus
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: cart.count > 0
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(),
                          ),
                        ),
                        child: Text(
                          '${cart.count} item · ${rupiah(cart.total)}',
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}