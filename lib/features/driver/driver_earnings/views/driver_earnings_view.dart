import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../injection_container.dart';
import 'package:go_router/go_router.dart';
import '../../../trips/data/models/trip_model.dart';
import '../../../trips/data/repos/trips_repo.dart';
import '../../driver_home/widgets/driver_bottom_nav.dart';
import '../../driver_profile/cubit/driver_profile_cubit.dart';
import '../../driver_profile/cubit/driver_profile_state.dart';
import '../cubit/driver_earnings_cubit.dart';
import '../cubit/driver_earnings_state.dart';
import '../data/models/driver_earnings_model.dart';

class DriverEarningsView extends StatefulWidget {
  const DriverEarningsView({super.key});

  @override
  State<DriverEarningsView> createState() => _DriverEarningsViewState();
}

class _DriverEarningsViewState extends State<DriverEarningsView> {
  /// Week being viewed: 0 = current, 1 = last week, … (browse all past weeks).
  int _weekOffset = 0;

  /// Selected bar index; null = auto (today for the current week, else the last
  /// day of the viewed week).
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    context.read<DriverEarningsCubit>().loadEarnings(weekOffset: _weekOffset);
    // Same source as the Profile screen (profile.profilePhotoUrl), not a
    // local file path, so the avatar stays in sync everywhere after upload.
    context.read<DriverProfileCubit>().loadProfile();
  }

  void _changeWeek(int delta) {
    final next = (_weekOffset + delta).clamp(0, 520); // up to ~10 years back
    if (next == _weekOffset) return;
    setState(() {
      _weekOffset = next;
      _selectedIndex = null; // recompute default for the new week
    });
    context.read<DriverEarningsCubit>().loadEarnings(weekOffset: _weekOffset);
  }

  String _todayStr() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  int _defaultIndex(List<DailyEarning> breakdown, String todayStr) {
    if (breakdown.isEmpty) return 0;
    final todayIdx = breakdown.indexWhere((d) => d.date == todayStr);
    if (todayIdx >= 0) return todayIdx; // current week → highlight today
    return breakdown.length - 1; // past week → highlight its last day
  }

  String _dayLabel(String day) =>
      (day.length > 3 ? day.substring(0, 3) : day).toUpperCase();

  String _weekLabel(DriverEarningsModel e) {
    final s = DateTime.tryParse(e.weekStart);
    final en = DateTime.tryParse(e.weekEnd);
    if (s == null || en == null) {
      return _weekOffset == 0 ? 'This week' : '$_weekOffset wk ago';
    }
    final start = '${_monthAbbr(s.month)} ${s.day}';
    final end =
        s.month == en.month ? '${en.day}' : '${_monthAbbr(en.month)} ${en.day}';
    return '$start - $end';
  }

  Widget _navArrow(IconData icon, VoidCallback? onTap) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon,
            size: 22,
            color: enabled ? AppColors.primary : AppColors.grey300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const DriverBottomNav(activeIndex: 1),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.widthPct(16),
                vertical: context.heightPct(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.menu, color: Colors.black, size: 24),
                  SizedBox(width: context.widthPct(16)),
                  Expanded(
                    child: Text('ZA2ZO2A',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: context.fontPct(18),
                            letterSpacing: 1.2)),
                  ),
                  BlocBuilder<DriverProfileCubit, DriverProfileState>(
                    builder: (context, state) {
                      final photoUrl = switch (state) {
                        DriverProfileLoaded(:final profile) =>
                          profile.profilePhotoUrl,
                        DriverProfileUpdating(:final profile) =>
                          profile.profilePhotoUrl,
                        _ => null,
                      };
                      return CircleAvatar(
                        radius: context.widthPct(14),
                        backgroundColor: Colors.blueGrey.shade800,
                        backgroundImage:
                            photoUrl != null ? NetworkImage(photoUrl) : null,
                        child: photoUrl == null
                            ? Icon(Icons.person,
                                color: Colors.amber.shade200,
                                size: context.widthPct(16))
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<DriverEarningsCubit, DriverEarningsState>(
                builder: (context, state) {
                  if (state is DriverEarningsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is DriverEarningsError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<DriverEarningsCubit>().loadEarnings(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is DriverEarningsLoaded) {
                    return _buildContent(context, state.earnings);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DriverEarningsModel e) {
    final breakdown = e.weeklyBreakdown;
    final maxAmount = breakdown.isEmpty
        ? 1.0
        : breakdown.map((d) => d.amount).reduce((a, b) => a > b ? a : b);
    final todayStr = _todayStr();
    final selected = _selectedIndex ?? _defaultIndex(breakdown, todayStr);

    return RefreshIndicator(
      onRefresh: () => context
          .read<DriverEarningsCubit>()
          .loadEarnings(weekOffset: _weekOffset),
      child: SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: context.heightPct(20)),
          Text('AVAILABLE BALANCE',
              style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0)),
          _balanceRow(context, e.pendingBalance),
          SizedBox(height: context.heightPct(16)),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                          vertical: context.heightPct(16)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(context.widthPct(50))),
                    ),
                    onPressed: () => context.push('/driver/payment'),
                    child: Text('Withdraw',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ),
                ),
              ),
              SizedBox(width: context.widthPct(12)),
              Container(
                padding: EdgeInsets.all(context.widthPct(14)),
                decoration: BoxDecoration(
                    color: AppColors.grey50,
                    borderRadius: BorderRadius.circular(context.widthPct(16))),
                child: Icon(Icons.receipt_long_outlined, color: AppColors.textPrimary),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(32)),
          // ── Weekly Pulse header + week navigation (browse previous weeks)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text('Weekly Pulse',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3(context)
                        .copyWith(fontWeight: FontWeight.bold)),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _navArrow(Icons.chevron_left, () => _changeWeek(1)),
                  SizedBox(width: context.widthPct(4)),
                  Text(_weekLabel(e),
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3)),
                  SizedBox(width: context.widthPct(4)),
                  // Can't browse into the future.
                  _navArrow(Icons.chevron_right,
                      _weekOffset > 0 ? () => _changeWeek(-1) : null),
                ],
              ),
            ],
          ),
          SizedBox(height: context.heightPct(16)),
          // ── CHART — responsive (Expanded bars), scaled to the week's max,
          //    default highlight = today, tap a bar to select + see details.
          Builder(
            builder: (context) {
              final barsHeight = context.heightPct(16).clamp(90.0, 160.0);
              if (breakdown.isEmpty) {
                return SizedBox(
                  height: barsHeight,
                  child: Center(
                    child: Text('No earnings this week',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                );
              }
              return SizedBox(
                height: barsHeight + 26,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(breakdown.length, (i) {
                    final d = breakdown[i];
                    final factor = maxAmount > 0 ? d.amount / maxAmount : 0.0;
                    return Expanded(
                      child: _Bar(
                        day: _dayLabel(d.day),
                        heightFactor: factor,
                        maxBarHeight: barsHeight,
                        selected: i == selected,
                        onTap: () {
                          setState(() => _selectedIndex = i);
                          _showDayDetails(context, d, e.currency);
                        },
                      ),
                    );
                  }),
                ),
              );
            },
          ),
          SizedBox(height: context.heightPct(24)),
          Row(
            children: [
              Expanded(
                child: _statColumn('TOTAL EARNINGS',
                    '${e.currency} ${e.totalEarnings.toStringAsFixed(0)}'),
              ),
              Container(width: 1, height: 40, color: AppColors.grey200),
              const SizedBox(width: 20),
              Expanded(
                child: _statColumn('TOTAL TRIPS', '${e.totalTrips}'),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(16)),
          Row(
            children: [
              Expanded(
                child: _statColumn('AVG FARE',
                    '${e.currency} ${e.avgFare.toStringAsFixed(1)}'),
              ),
              Container(width: 1, height: 40, color: AppColors.grey200),
              const SizedBox(width: 20),
              Expanded(
                child: _statColumn('LIFETIME',
                    '${e.currency} ${e.totalLifetime.toStringAsFixed(0)}'),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(32)),
        ],
      ),
      ),
    );
  }

  Widget _balanceRow(BuildContext context, double amount) {
    final whole = amount.toInt().toString();
    final frac = (amount - amount.toInt()).toStringAsFixed(2).substring(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text('EGP $whole',
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h1(context).copyWith(
                  fontSize: context.fontPct(48),
                  fontWeight: FontWeight.w900)),
        ),
        Text(frac,
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
      ],
    );
  }

  Widget _statColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        Text(value,
            style: AppTextStyles.h3(context)
                .copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _monthAbbr(int m) {
    const months = [
      '', 'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return months[m];
  }

  /// Bottom sheet with a single day's earnings breakdown: total earned, trip
  /// count (from the backend weekly aggregate) and the list of that day's trips
  /// (filtered from real trip history by the bar's own date).
  void _showDayDetails(BuildContext context, DailyEarning d, String currency) {
    final dateStr = d.date.isNotEmpty ? d.date : null;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(context.widthPct(24))),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: FutureBuilder<List<TripModel>>(
            future: sl<TripsRepo>().getTripHistory(limit: 50),
            builder: (ctx, snap) {
              final all = snap.data ?? const <TripModel>[];
              final dayTrips = dateStr == null
                  ? const <TripModel>[]
                  : all.where((t) => t.date == dateStr).toList();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dateStr != null ? '${d.day}  •  $dateStr' : d.day,
                    style: AppTextStyles.h3(context)
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statColumn('EARNED',
                            '$currency ${d.amount.toStringAsFixed(0)}'),
                      ),
                      Expanded(child: _statColumn('TRIPS', '${d.trips}')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  if (snap.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (dayTrips.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text('No trips on this day',
                          style: TextStyle(color: AppColors.textSecondary)),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: dayTrips.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final t = dayTrips[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text('${t.pickup} → ${t.dropoff}',
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: t.time.isNotEmpty ? Text(t.time) : null,
                            trailing: Text(
                              '$currency ${t.price.toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

}

class _Bar extends StatelessWidget {
  final String day;

  /// 0..1 height relative to the week's max earning day.
  final double heightFactor;

  /// Pixel height of a full (factor == 1) bar.
  final double maxBarHeight;
  final bool selected;
  final VoidCallback? onTap;

  const _Bar({
    required this.day,
    required this.heightFactor,
    required this.maxBarHeight,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final f = heightFactor.isNaN ? 0.0 : heightFactor.clamp(0.0, 1.0);
    final barPx = (f * maxBarHeight).clamp(6.0, maxBarHeight);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: barPx,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ),
          const SizedBox(height: 8),
          Text(day,
              maxLines: 1,
              style: TextStyle(
                  fontSize: 10,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
