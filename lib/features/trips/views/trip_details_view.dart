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
        title: Text(AppLocalizations.of(context).tdTitle, style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_trip == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? AppLocalizations.of(context).tdNotFound, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: Text(AppLocalizations.of(context).actionRetry)),
          ],
        ),
      );
    }

    final trip = _trip!;
    final cancelled = trip.isCancelled;

    return ListView(
      padding: EdgeInsets.all(context.widthPct(16)),
      children: [
        // ── Status + fare header
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.widthPct(10),
                      vertical: context.heightPct(6),
                    ),
                    decoration: BoxDecoration(
                      color: cancelled ? AppColors.error : AppColors.success,
                      borderRadius: BorderRadius.circular(context.widthPct(6)),
                    ),
                    child: Text(
                      cancelled ? AppLocalizations.of(context).tdCancelled : AppLocalizations.of(context).tdCompleted,
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    trip.price > 0 ? 'EGP ${trip.price.toStringAsFixed(2)}' : '—',
                    style: AppTextStyles.h2(context)
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (trip.date.isNotEmpty) ...[
                SizedBox(height: context.heightPct(12)),
                _InfoRow(
                  icon: Icons.event,
                  label: AppLocalizations.of(context).tdDate,
                  value: '${trip.date}${trip.time.isNotEmpty ? '  •  ${trip.time}' : ''}',
                ),
              ],
              if (trip.distanceKm != null) ...[
                SizedBox(height: context.heightPct(8)),
                _InfoRow(
                  icon: Icons.straighten,
                  label: AppLocalizations.of(context).tdDistance,
                  value: '${trip.distanceKm!.toStringAsFixed(1)} km',
                ),
              ],
            ],
          ),
        ),

        SizedBox(height: context.heightPct(16)),

        // ── Route
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).tdRoute,
                  style: AppTextStyles.h3(context)
                      .copyWith(fontWeight: FontWeight.bold)),
              SizedBox(height: context.heightPct(12)),
              Row(
                children: [
                  Column(
                    children: [
                      Icon(Icons.circle,
                          color: AppColors.primary, size: context.fontPct(12)),
                      Container(
                        width: 2,
                        height: context.heightPct(32),
                        color: AppColors.grey300,
                      ),
                      Icon(Icons.location_on,
                          color: AppColors.grey500, size: context.fontPct(14)),
                    ],
                  ),
                  SizedBox(width: context.widthPct(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _labelled(context, AppLocalizations.of(context).tripPickup, trip.pickup),
                        SizedBox(height: context.heightPct(18)),
                        _labelled(context, AppLocalizations.of(context).tdDropoff, trip.dropoff),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── Participants
        if (trip.driverName != null || trip.riderName != null) ...[
          SizedBox(height: context.heightPct(16)),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).tdPeople,
                    style: AppTextStyles.h3(context)
                        .copyWith(fontWeight: FontWeight.bold)),
                if (trip.driverName != null) ...[
                  SizedBox(height: context.heightPct(12)),
                  _Person(
                    role: AppLocalizations.of(context).roleDriver,
                    name: trip.driverName!,
                    rating: trip.driverRating,
                  ),
                ],
                if (trip.riderName != null) ...[
                  SizedBox(height: context.heightPct(12)),
                  _Person(
                    role: AppLocalizations.of(context).roleRider,
                    name: trip.riderName!,
                    rating: trip.riderRating,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _labelled(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.bodySmall(context)
                .copyWith(color: AppColors.textSecondary)),
        Text(value,
            style: AppTextStyles.bodyMedium(context)
                .copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: context.fontPct(16), color: AppColors.textSecondary),
        SizedBox(width: context.widthPct(8)),
        Text('$label:  ',
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary)),
        Expanded(
          child: Text(value,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}

class _Person extends StatelessWidget {
  final String role;
  final String name;
  final double? rating;

  const _Person({required this.role, required this.name, this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: context.widthPct(22),
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Icon(Icons.person, color: AppColors.primary),
        ),
        SizedBox(width: context.widthPct(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary)),
              Text(name,
                  style: AppTextStyles.bodyLarge(context)
                      .copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        if (rating != null && rating! > 0)
          Row(
            children: [
              Icon(Icons.star,
                  color: AppColors.warning, size: context.fontPct(16)),
              SizedBox(width: context.widthPct(4)),
              Text(rating!.toStringAsFixed(1),
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
      ],
    );
  }
}
