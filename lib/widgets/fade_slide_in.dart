import 'package:flutter/material.dart';

/// Item muncul satu per satu: turun dari atas sambil memudar.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    // Hanya 10 item pertama yang dianimasikan agar scroll tetap ringan.
    if (index > 10) return child;

    const base = 350;
    final delay = index * 50;
    final total = base + delay;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * -16),
          child: child,
        ),
      ),
      child: child,
    );
  }
}