import 'package:PiliPlus/common/widgets/video_card/video_card_transition.dart'
    show AppleSpringCurve;
import 'package:material_ui/material_ui.dart';

/// https://github.com/qq326646683/interactiveviewer_gallery

/// A [PageRoute] with a semi transparent background.
///
/// Similar to calling [showDialog] except it can be used with a [Navigator] to
/// show a [Hero] animation.
class HeroDialogRoute<T> extends PageRoute<T> {
  HeroDialogRoute({
    required this.pageBuilder,
  });

  final RoutePageBuilder pageBuilder;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  static final Curve _openSpring = AppleSpringCurve(
    response: 0.42,
    dampingRatio: 0.88,
    durationSeconds: 0.46,
  );
  static final Curve _closeSpring = AppleSpringCurve(
    response: 0.34,
    dampingRatio: 0.90,
    durationSeconds: 0.38,
  );

  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 380);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final springCurved = CurvedAnimation(
      parent: animation,
      curve: _openSpring,
      reverseCurve: FlippedCurve(_closeSpring),
    );
    final fadeCurved = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      reverseCurve: const Interval(0.40, 1.0, curve: Curves.easeIn),
    );
    return FadeTransition(
      opacity: fadeCurved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1.0).animate(springCurved),
        child: child,
      ),
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: pageBuilder(context, animation, secondaryAnimation),
    );
  }
}
