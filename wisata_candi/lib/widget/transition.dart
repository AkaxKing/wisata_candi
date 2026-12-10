// FILE: lib/widget/app_transitions.dart
import 'package:flutter/material.dart';

/// Transisi fade + slide untuk SEMUA perpindahan halaman
class FadeSlideTransitionsBuilder extends PageTransitionsBuilder {
  const FadeSlideTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Widget muncul bertahap (fade + geser). `index` mengatur delay antar item.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  final Offset offset;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = const Offset(0, 24),
  });

  @override
  Widget build(BuildContext context) {
    final extra = (index * 80).clamp(0, 600).toInt();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + extra),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(offset.dx * (1 - v), offset.dy * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}