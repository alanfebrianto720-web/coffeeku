import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../utils/format.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/state_view.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  void _openForm(BuildContext context, [Product? product]) {
    Navigator.push(
      context,
      // Data produk dikirim ke halaman form lewat constructor.
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final products = context.read<ProductProvider>();
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${product.name} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await products.delete(product.id!);
      cart.remove(product.id!);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: StateView(
        loading: provider.loading,
        error: provider.error,
        isEmpty: provider.products.isEmpty,
        emptyText: 'Belum ada produk',
        onRetry: provider.load,
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: provider.products.length,
          itemBuilder: (context, i) {
            final p = provider.products[i];
            return FadeSlideIn(
              index: i,
              child: ListTile(
                title: Text(p.name),
                subtitle: Text('${p.category} · ${rupiah(p.price)}'),
                onTap: () => _openForm(context, p),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, p),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}