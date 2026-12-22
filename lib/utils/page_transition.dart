import 'package:flutter/material.dart';

/// Halaman turun halus dari atas sambil memudar, seperti dropdown.
class DropDownPageTransitionsBuilder extends PageTransitionsBuilder {
  const DropDownPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final opacity = animation.drive(CurveTween(curve: Curves.easeOut));
    final offset = animation.drive(
      Tween<Offset>(begin: const Offset(0, -0.08), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(position: offset, child: child),
    );
  }
}