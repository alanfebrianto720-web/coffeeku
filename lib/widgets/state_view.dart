import 'package:flutter/material.dart';

/// Menampilkan keadaan loading, error, atau kosong; selain itu menampilkan child.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.loading,
    required this.error,
    required this.isEmpty,
    required this.emptyText,
    required this.onRetry,
    required this.child,
  });

  final bool loading;
  final String? error;
  final bool isEmpty;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (isEmpty) return Center(child: Text(emptyText));
    return child;
  }
}