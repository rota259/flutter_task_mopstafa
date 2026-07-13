import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../data/models/driver_model.dart';
import '../../cubit/driver_profile_cubit.dart';

class GoalProgressCard extends StatelessWidget {
  final DriverModel profile;

  const GoalProgressCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final progress = profile.goalProgress;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = context.widthPct(40);
    final barMaxWidth = screenWidth - horizontalPadding;
    final hasGoal = profile.targetTrips > 0 || profile.weeklyTargetTrips > 0;

    return PressableScale(
      onTap: () => _showSetGoalDialog(context),
      child: Container(
        padding: EdgeInsets.all(context.widthPct(20)),
        decoration: BoxDecoration(
          color: const Color(0xFF151D29),
          borderRadius: BorderRadius.circular(context.widthPct(20)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TRIP GOAL',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Icon(Icons.edit, color: Colors.white38, size: 14),
              ],
            ),
            SizedBox(height: context.heightPct(8)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  profile.goalProgressPercentText,
                  style: AppTextStyles.h1(context).copyWith(
                    color: const Color(0xFFE91E63),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  hasGoal
                      ? ' \u00B7 ${profile.activeGoalCompleted} / ${profile.activeGoalTarget} trips'
                          '${profile.activeGoalPeriodLabel.isNotEmpty ? ' (${profile.activeGoalPeriodLabel})' : ''}'
                      : ' \u00B7 Tap to set goal',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            SizedBox(height: context.heightPct(12)),
            Stack(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Container(
                  height: 6,
                  width: barMaxWidth * progress,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSetGoalDialog(BuildContext context) {
    final dailyCtrl = TextEditingController(
      text: profile.dailyTargetTrips > 0 ? profile.dailyTargetTrips.toString() : '',
    );
    final weeklyCtrl = TextEditingController(
      text: profile.weeklyTargetTrips > 0 ? profile.weeklyTargetTrips.toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Trip Goals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dailyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily trip target',
                hintText: 'e.g. 5',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weeklyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weekly trip target',
                hintText: 'e.g. 30',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final daily = int.tryParse(dailyCtrl.text) ?? 0;
              final weekly = int.tryParse(weeklyCtrl.text) ?? 0;
              if (daily > 0 || weekly > 0) {
                context.read<DriverProfileCubit>().setGoals(daily, weekly);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
