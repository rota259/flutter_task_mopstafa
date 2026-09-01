part of '../safety_view.dart';

class _SosHoldButton extends StatefulWidget {
  final bool busy;
  final VoidCallback onActivated;
  const _SosHoldButton({required this.busy, required this.onActivated});

  @override
  State<_SosHoldButton> createState() => _SosHoldButtonState();
}

class _SosHoldButtonState extends State<_SosHoldButton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Strong confirmation the SOS actually fired (hold-to-activate done).
        HapticFeedback.heavyImpact();
        widget.onActivated();
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: widget.busy ? null : (_) => _controller.forward(),
      onLongPressEnd: (_) {
        if (_controller.status != AnimationStatus.completed) {
          _controller.reverse();
        }
      },
      onLongPressCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(32),
                  vertical: context.heightPct(14),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: widget.busy
                    ? SizedBox(
                        width: context.widthPct(18),
                        height: context.widthPct(18),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(
                        AppLocalizations.of(context).safetySosHold,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: context.fontPct(13),
                          letterSpacing: 1.1,
                        ),
                      ),
              ),
              if (_controller.value > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(context.widthPct(50)),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: _controller.value,
                          child: Container(
                            color: AppColors.darkRed.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ── Call 122 ──────────────────────────────────────────────────────────────
