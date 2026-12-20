import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/sale_provider.dart';
import '../utils/format.dart';
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _paid = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final sales = context.read<SaleProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final total = cart.total;
    final paid = int.parse(_paid.text);

    setState(() => _saving = true);
    try {
      await sales.checkout(cart.items, total, paid);
      cart.clear();
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Berhasil. Kembalian ${rupiah(paid - total)}')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: cart.items.isEmpty
          ? const Center(child: Text('Keranjang kosong'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final item in cart.items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.product.name),
                      subtitle: Text(rupiah(item.subtotal)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () => cart.decrease(item.product.id!),
                          ),
                          Text('${item.qty}'),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () => cart.add(item.product),
                          ),
                        ],
                      ),
                    ),
                  const Divider(),
                  Text(
                    'Total: ${rupiah(cart.total)}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _paid,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Uang dibayar',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final paid = int.tryParse(v ?? '');
                      if (paid == null) return 'Masukkan jumlah uang';
                      if (paid < cart.total) return 'Uang kurang';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _checkout,
                    child: Text(_saving ? 'Menyimpan...' : 'Bayar'),
                  ),
                ],
              ),
            ),
    );
  }
}