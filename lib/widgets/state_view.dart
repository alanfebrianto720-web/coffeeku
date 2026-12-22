import 'package:flutter/material.dart';

import 'skeleton.dart';

/// Menampilkan skeleton saat loading, lalu galat, kosong, atau isi.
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
    final Widget content;
    if (loading) {
      content = const SkeletonList(key: ValueKey('loading'));
    } else if (error != null) {
      content = Center(
        key: const ValueKey('error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      );
    } else if (isEmpty) {
      content = Center(key: const ValueKey('empty'), child: Text(emptyText));
    } else {
      content = KeyedSubtree(key: const ValueKey('content'), child: child);
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: content,
    );
  }
}