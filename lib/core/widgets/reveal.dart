import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_motion.dart';

/// Marks the moment a piece of content first appears, so [Reveal]s inside it
/// play their entrance only then.
///
/// Wrap a screen's loaded content in a scope. Items built inside the scope's
/// first [window] fade and rise in, staggered by index; items built later —
/// because the user scrolled them into view, or came back to them — simply
/// appear. Entrances are a welcome, not something that replays on every
/// scroll.
class RevealScope extends StatefulWidget {
  final Widget child;
  final Duration window;

  const RevealScope({
    super.key,
    required this.child,
    this.window = const Duration(milliseconds: 900),
  });

  @override
  State<RevealScope> createState() => _RevealScopeState();
}

class _RevealScopeState extends State<RevealScope> {
  final DateTime _mountedAt = DateTime.now();

  @override
  Widget build(BuildContext context) => _RevealScopeData(
        mountedAt: _mountedAt,
        window: widget.window,
        child: widget.child,
      );
}

class _RevealScopeData extends InheritedWidget {
  final DateTime mountedAt;
  final Duration window;
  const _RevealScopeData({
    required this.mountedAt,
    required this.window,
    required super.child,
  });

  bool get isOpen => DateTime.now().difference(mountedAt) < window;

  @override
  bool updateShouldNotify(_RevealScopeData old) => old.mountedAt != mountedAt;
}

/// Fades and lifts [child] in, delayed by its [index] in a sequence.
///
/// Outside a [RevealScope] it always plays (use for one-off elements such as
/// a success mark). Inside one it plays only while the scope is fresh.
class Reveal extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final double offsetY;
  final Duration? duration;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.offsetY = 18,
    this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final scope =
        context.getInheritedWidgetOfExactType<_RevealScopeData>();
    if (scope != null && !scope.isOpen) return child;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final d = AppMotion.staggerFor(index, offset: delay);
    final dur = duration ?? AppMotion.slow;
    return child
        .animate(delay: d)
        .fadeIn(duration: dur, curve: AppMotion.emphasized)
        .moveY(
          begin: offsetY,
          end: 0,
          duration: dur,
          curve: AppMotion.emphasized,
        );
  }
}
