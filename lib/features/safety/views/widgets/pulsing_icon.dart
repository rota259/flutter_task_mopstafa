part of '../safety_view.dart';

class _PulsingIcon extends StatefulWidget {
  final double size;
  const _PulsingIcon({required this.size});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.size + (t * 16),
          height: widget.size + (t * 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15 - t * 0.08),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: child,
        );
      },
      child: Container(
        padding: EdgeInsets.all(widget.size * 0.28),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.emergency_share_rounded,
          color: Colors.white,
          size: widget.size * 0.45,
        ),
      ),
    );
  }
}

/// Real SOS pattern: hold for ~900ms with a visible fill-up ring so it can't
/// be triggered by an accidental tap, but still fires fast under panic.
