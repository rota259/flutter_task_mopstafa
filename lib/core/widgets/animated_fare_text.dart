import 'package:flutter/material.dart';

/// Animates a fare value counting up from its previous value to a new one
/// whenever it changes — purely cosmetic (no data/state impact), used by
/// every rider-side sheet that shows a fare number.
class AnimatedFareText extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String prefix;

  const AnimatedFareText({
    super.key,
    required this.value,
    this.style,
    this.prefix = 'EGP ',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return Text('$prefix${animatedValue.toStringAsFixed(2)}', style: style);
      },
    );
  }
}
