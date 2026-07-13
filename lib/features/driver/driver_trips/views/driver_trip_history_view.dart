import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/services/session_manager.dart';
import '../../../../core/utils/online_time_format.dart';
import '../../../../injection_container.dart';
import '../../../trips/data/models/trip_model.dart';
import '../../../trips/data/repos/trips_repo.dart';
import '../../../trips/views/widgets/trip_history_card.dart';
import '../../driver_earnings/cubit/driver_earnings_cubit.dart';
import '../../driver_earnings/cubit/driver_earnings_state.dart';
import '../../driver_home/widgets/driver_bottom_nav.dart';

class DriverTripHistoryView extends StatefulWidget {
  const DriverTripHistoryView({super.key});

  @override
  State<DriverTripHistoryView> createState() => _DriverTripHistoryViewState();
}

class _DriverTripHistoryViewState extends State<DriverTripHistoryView> {
  List<TripModel>? _trips;
  String? _error;
  bool _loading = true;
  int? _weekOnlineSeconds;

  @override
  void initState() {
    super.initState();
    _load();
    _loadOnlineWeek();
    context.read<DriverEarningsCubit>().loadEarnings();
  }

  Future<void> _loadOnlineWeek() async {
    final secs = await sl<SessionManager>().onlineSecondsThisWeek();
    if (!mounted) return;
    setState(() => _weekOnlineSeconds = secs);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final trips = await sl<TripsRepo>().getTripHistory(page: 1, limit: 50);
      if (!mounted) return;
      setState(() {
        _trips = trips;
        _loading = false;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.go('/driver/home'),
        ),
        title: Text('Trip History', style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _onlineWeekBar(context),
          _summaryBar(context),
          const Divider(height: 1),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: const DriverBottomNav(activeIndex: 2),
    );
  }

  Widget _onlineWeekBar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.grey100,
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('Online this week: ',
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600)),
          Text(
            _weekOnlineSeconds == null
                ? '—'
                : formatHoursMinutes(_weekOnlineSeconds!),
            style: TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _summaryBar(BuildContext context) {
    return BlocBuilder<DriverEarningsCubit, DriverEarningsState>(
      builder: (context, state) {
        if (state is! DriverEarningsLoaded) {
          return const SizedBox(height: 8);
        }
        final e = state.earnings;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: AppColors.grey50,
          child: Row(
            children: [
              _summaryChip('Trips', '${e.totalTrips}'),
              const SizedBox(width: 12),
              _summaryChip('Earnings', '${e.currency} ${e.totalEarnings.toStringAsFixed(0)}'),
              const SizedBox(width: 12),
              _summaryChip('Avg Fare', '${e.currency} ${e.avgFare.toStringAsFixed(1)}'),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryChip(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    final trips = _trips ?? [];
    if (trips.isEmpty) {
      return const Center(child: Text('No trips yet'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: trips.length,
        itemBuilder: (context, i) {
          final t = trips[i];
          return TripHistoryCard(
            trip: t,
            onTap: () => context.push('/trip-details/${t.id}', extra: t),
          );
        },
      ),
    );
  }
}
