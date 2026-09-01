import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';

/// Soft breathing pulse behind the "looking for a driver" spinner — same
/// technique as the Safety screen's SOS pulse icon, reused here for a
/// consistent animated-searching language across the app.
class TripSearchPulseIcon extends StatefulWidget {
  final double size;
  const TripSearchPulseIcon({super.key, required this.size});

  @override
  State<TripSearchPulseIcon> createState() => _TripSearchPulseIconState();
}

class _TripSearchPulseIconState extends State<TripSearchPulseIcon>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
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
          width: widget.size + (t * 10),
          height: widget.size + (t * 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12 - t * 0.06),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: child,
        );
      },
      child: SizedBox(
        width: widget.size * 0.55,
        height: widget.size * 0.55,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
      ),
    );
  }
}

/// The PIN box gets a slow glow pulse so it draws the rider's eye — this is
/// the code they read aloud to the driver to start the trip.
class TripPulsingPinCard extends StatefulWidget {
  final String pin;
  const TripPulsingPinCard({super.key, required this.pin});

  @override
  State<TripPulsingPinCard> createState() => _TripPulsingPinCardState();
}

class _TripPulsingPinCardState extends State<TripPulsingPinCard>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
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
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06 + t * 0.04),
            borderRadius: BorderRadius.circular(context.widthPct(16)),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15 + t * 0.15),
            ),
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          Text(AppLocalizations.of(context).tripSharePin,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary)),
          SizedBox(height: context.heightPct(6)),
          Text(
            widget.pin,
            style: TextStyle(
              fontSize: context.fontPct(34),
              fontWeight: FontWeight.w800,
              letterSpacing: 8,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
