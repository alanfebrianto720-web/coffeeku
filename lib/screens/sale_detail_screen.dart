import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sale.dart';
import '../providers/sale_provider.dart';
import '../utils/format.dart';
import '../widgets/state_view.dart';

class SaleDetailScreen extends StatefulWidget {
  const SaleDetailScreen({super.key, required this.sale});

  final Sale sale;

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  late Future<List<SaleItem>> _items = _load();

  Future<List<SaleItem>> _load() =>
      context.read<SaleProvider>().itemsOf(widget.sale.id!);

  @override
  Widget build(BuildContext context) {
    final sale = widget.sale;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: FutureBuilder<List<SaleItem>>(
        future: _items,
        builder: (context, snapshot) {
          final items = snapshot.data ?? [];
          return StateView(
            loading: snapshot.connectionState != ConnectionState.done,
            error: snapshot.hasError ? 'Gagal memuat detail' : null,
            isEmpty: items.isEmpty,
            emptyText: 'Tidak ada item',
            onRetry: () => setState(() {
              _items = _load();
            }),
            child: ListView(
              children: [
                ListTile(title: Text(tanggal(sale.date))),
                for (final item in items)
                  ListTile(
                    title: Text(item.name),
                    subtitle: Text('${item.qty} x ${rupiah(item.price)}'),
                    trailing: Text(rupiah(item.subtotal)),
                  ),
                const Divider(),
                ListTile(
                  title: const Text('Total'),
                  trailing: Text(rupiah(sale.total)),
                ),
                ListTile(
                  title: const Text('Dibayar'),
                  trailing: Text(rupiah(sale.paid)),
                ),
                ListTile(
                  title: const Text('Kembalian'),
                  trailing: Text(rupiah(sale.change)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}