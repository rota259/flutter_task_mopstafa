import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';

class DriverStatsRow extends StatelessWidget {
  final int totalTrips;

  /// Online time already banked earlier today (from previous sessions).
  final Duration accumulatedOnlineToday;

  /// Start of the current online segment (null = offline). While non-null the
  /// ONLINE box ticks live; the displayed value is today's running total.
  final DateTime? onlineSince;
  final double acceptanceRate;

  const DriverStatsRow({
    super.key,
    this.totalTrips = 0,
    this.accumulatedOnlineToday = Duration.zero,
    this.onlineSince,
    this.acceptanceRate = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
      child: Row(
        children: [
          _TopStatBox(title: 'TRIPS', value: '$totalTrips'),
          SizedBox(width: context.widthPct(8)),
          _TopStatBox(
            title: 'ONLINE',
            valueWidget: _OnlineDurationText(
              accumulated: accumulatedOnlineToday,
              onlineSince: onlineSince,
            ),
          ),
          SizedBox(width: context.widthPct(8)),
          _TopStatBox(
            title: 'ACCEPT %',
            value: '${acceptanceRate.toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

/// Self-ticking text showing today's total online time. Owns its own 1s timer
/// (only while online) so just this small widget rebuilds, not the map behind
/// it. Value = time banked earlier today + the current live segment. The daily
/// reset itself is handled by the session store (new calendar day → 0).
class _OnlineDurationText extends StatefulWidget {
  final Duration accumulated;
  final DateTime? onlineSince;

  const _OnlineDurationText({required this.accumulated, this.onlineSince});

  @override
  State<_OnlineDurationText> createState() => _OnlineDurationTextState();
}

class _OnlineDurationTextState extends State<_OnlineDurationText> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(_OnlineDurationText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onlineSince != widget.onlineSince) _syncTicker();
  }

  /// Run the 1s ticker only while online; stop it when offline.
  void _syncTicker() {
    _ticker?.cancel();
    if (widget.onlineSince != null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int _totalSeconds() {
    var seconds = widget.accumulated.inSeconds;
    final since = widget.onlineSince;
    if (since != null) {
      final live = DateTime.now().difference(since).inSeconds;
      if (live > 0) seconds += live;
    }
    return seconds < 0 ? 0 : seconds;
  }

  String _format() {
    final seconds = _totalSeconds();
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _format(),
      maxLines: 1,
      style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.w900),
    );
  }
}

class _TopStatBox extends StatelessWidget {
  final String title;
  final String? value;

  /// Optional custom value widget (used by the live ONLINE counter).
  final Widget? valueWidget;

  const _TopStatBox({required this.title, this.value, this.valueWidget})
      : assert(value != null || valueWidget != null);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: context.heightPct(12),
          horizontal: context.widthPct(8),
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.widthPct(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: context.fontPct(10),
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: context.heightPct(4)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: valueWidget ??
                  Text(
                    value!,
                    maxLines: 1,
                    style: AppTextStyles.h3(
                      context,
                    ).copyWith(fontWeight: FontWeight.w900),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
