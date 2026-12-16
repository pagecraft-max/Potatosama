import 'package:flutter/material.dart';

/// Shrinks its child slightly while touched. It only listens to pointers, so
/// taps, long presses and scrolling keep working as before.
class PressScale extends StatefulWidget {
  final Widget child;

  const PressScale({super.key, required this.child});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  Offset? _start;

  void _release() {
    if (_start != null) setState(() => _start = null);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Listener(
      onPointerDown: (event) => setState(() => _start = event.position),
      onPointerMove: (event) {
        // A finger that moves is scrolling, so let go.
        final start = _start;
        if (start != null && (event.position - start).distance > 12) _release();
      },
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedScale(
        scale: _start != null && !reduceMotion ? 0.95 : 1.0,
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
