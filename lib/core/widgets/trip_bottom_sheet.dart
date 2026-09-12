import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/responsive.dart';

/// Shared rounded-top card container used by every rider-side trip bottom
/// sheet/panel (destination confirmation, searching/accepted/in-progress/
/// completed/cancelled status cards, cancel-trip sheet) so they all read as
/// one consistent surface instead of each screen inventing its own shadow/
/// radius. Purely visual — callers still own their own content/state.
class TripBottomSheet extends StatelessWidget {
  final Widget child;
  final bool showHandle;
  final EdgeInsetsGeometry? padding;

  const TripBottomSheet({
    super.key,
    required this.child,
    this.showHandle = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ??
          EdgeInsets.fromLTRB(
            context.widthPct(20),
            context.heightPct(14),
            context.widthPct(20),
            context.heightPct(20),
          ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(context.widthPct(24))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHandle) ...[
              Center(
                child: Container(
                  width: context.widthPct(40),
                  height: context.heightPct(4),
                  decoration: BoxDecoration(
                    color: AppColors.grey300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: context.heightPct(14)),
            ],
            // Flexible so a tall panel (e.g. the arrival + PIN entry, especially
            // with the keyboard open) is bounded by the sheet's max height and
            // its inner scroll view actually scrolls — instead of the Column
            // taking the child's full intrinsic height and overflowing.
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
