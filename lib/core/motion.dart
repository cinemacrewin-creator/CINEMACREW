import 'package:flutter/material.dart';

/// Motion tokens. All drawers/expansions use cubic-bezier(0.22, 1, 0.36, 1).
abstract final class Motion {
  static const ease = Cubic(0.22, 1, 0.36, 1);
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 520);
}

/// Page transition: soft fade + 4% rise, using the brand curve.
class CinemaPageRoute<T> extends PageRouteBuilder<T> {
  CinemaPageRoute({required WidgetBuilder builder, super.settings, super.fullscreenDialog})
      : super(
          transitionDuration: Motion.slow,
          reverseTransitionDuration: Motion.medium,
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, animation, secondary, child) {
            final curved = CurvedAnimation(parent: animation, curve: Motion.ease, reverseCurve: Curves.easeIn);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        );
}
