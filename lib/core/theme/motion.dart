import 'package:flutter/material.dart';

/// Motion tokens. Quick and springy for touches, smooth for navigation.
class AppMotion {
  AppMotion._();

  static const press = Duration(milliseconds: 110);
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);

  static const standard = Curves.easeOutCubic;
  static const emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const spring = Curves.easeOutBack;
}

/// Page transition used everywhere: the new page rises slightly and fades in
/// while the old one recedes a touch.
class HeroPageTransitionsBuilder extends PageTransitionsBuilder {
  const HeroPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(parent: animation, curve: AppMotion.emphasized, reverseCurve: Curves.easeInCubic);
    final exit = CurvedAnimation(parent: secondaryAnimation, curve: AppMotion.standard);
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(exit),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.97).animate(exit),
        child: FadeTransition(
          opacity: enter,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(enter),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Route with the app's transition, for code that pushes pages directly.
Route<T> heroRoute<T>(Widget page) => MaterialPageRoute<T>(builder: (_) => page);
