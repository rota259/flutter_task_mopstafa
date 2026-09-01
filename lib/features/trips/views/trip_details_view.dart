import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/network/api_error.dart';
import '../../../core/utils/responsive.dart';
import '../../../injection_container.dart';
import '../data/models/trip_model.dart';
import '../data/repos/trips_repo.dart';

part 'widgets/trip_details_cards.dart';
part 'widgets/trip_details_route.dart';
part 'widgets/trip_details_widgets.dart';

/// Full details for a single trip. Receives the tapped [TripModel] via
/// `extra` for instant display and (re)loads GET /api/trips/:id so it also
/// works from a deep link where no object was passed.
class TripDetailsView extends StatefulWidget {
  final String tripId;
  final TripModel? initialTrip;

  const TripDetailsView({super.key, required this.tripId, this.initialTrip});

  @override
  State<TripDetailsView> createState() => _TripDetailsViewState();
}

class _TripDetailsViewState extends State<TripDetailsView> {
  TripModel? _trip;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _trip = widget.initialTrip;
    if (_trip == null) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final trip = await sl<TripsRepo>().getTripById(widget.tripId);
      if (!mounted) return;
      setState(() {
        _trip = trip;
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
      backgroundColor: AppColors.grey100,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(AppLocalizations.of(context).tdTitle,
            style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_trip == null) {
      final l10n = AppLocalizations.of(context);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? l10n.tdNotFound, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: Text(l10n.actionRetry)),
          ],
        ),
      );
    }

    final trip = _trip!;
    return ListView(
      padding: EdgeInsets.all(context.widthPct(16)),
      children: [
        _StatusCard(trip: trip),
        SizedBox(height: context.heightPct(16)),
        _RouteCard(trip: trip),
        if (trip.driverName != null || trip.riderName != null) ...[
          SizedBox(height: context.heightPct(16)),
          _PeopleCard(trip: trip),
        ],
      ],
    );
  }
}
