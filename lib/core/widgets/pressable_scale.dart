import 'package:flutter/material.dart';

/// Wraps a tappable child with a subtle scale-down-on-press effect.
///
/// Two modes:
///  - [onTap] omitted: the child owns its own tap handling (e.g. an
///    ElevatedButton). Uses [Listener] (raw pointer events), which never
///    claims the gesture arena, so the child's onPressed/disabled/ripple
///    behavior is completely untouched — this wrapper is purely decorative.
///  - [onTap] provided: for children with no tap handling of their own
///    (e.g. a plain Container/Row acting as a custom button). Behaves like
///    a [GestureDetector] with matching press-scale feedback.
class PressableScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;

  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.onTap,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled) return;
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scaled = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: widget.child,
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.enabled ? widget.onTap : null,
        child: scaled,
      );
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: scaled,
    );
  }
}
