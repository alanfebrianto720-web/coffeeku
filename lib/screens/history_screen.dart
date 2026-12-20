import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/sale_provider.dart';
import '../utils/format.dart';
import '../widgets/state_view.dart';
import 'sale_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaleProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: StateView(
        loading: provider.loading,
        error: provider.error,
        isEmpty: provider.sales.isEmpty,
        emptyText: 'Belum ada transaksi',
        onRetry: provider.load,
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: ListTile(
                title: Text('Hari ini: ${provider.today.length} transaksi'),
                subtitle: Text(
                  rupiah(provider.todayTotal),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.sales.length,
                itemBuilder: (context, i) {
                  final sale = provider.sales[i];
                  return ListTile(
                    title: Text(rupiah(sale.total)),
                    subtitle: Text(tanggal(sale.date)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SaleDetailScreen(sale: sale),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}