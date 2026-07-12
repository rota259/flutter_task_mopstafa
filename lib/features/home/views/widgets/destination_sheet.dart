import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../injection_container.dart';
import '../../../trip/data/models/trip_models.dart';
import '../../../trip/data/repos/maps_repo.dart';
import '../../../trip/data/repos/trip_repo.dart';
import '../../cubit/home_cubit.dart';
import '../../cubit/home_state.dart';

class DestinationSheet extends StatefulWidget {
  final HomeLoaded state;
  const DestinationSheet({super.key, required this.state});

  @override
  State<DestinationSheet> createState() => _DestinationSheetState();
}

class _DestinationSheetState extends State<DestinationSheet> {
  bool _requesting = false;
  double? _fare;
  double? _distanceKm;
  bool _fareLoading = false;
  String? _fareKey;

  @override
  void initState() {
    super.initState();
    _recalcFare();
  }

  @override
  void didUpdateWidget(covariant DestinationSheet old) {
    super.didUpdateWidget(old);
    _recalcFare(); // origin or destination may have changed
  }

  // ── Fare estimate (recomputed from chosen origin → destination) ──────────
  Future<void> _recalcFare() async {
    final origin = widget.state.originCoords;
    final dest = widget.state.selectedDestinationCoords;
    if (origin == null || dest == null) return;
    final key = '${origin.latitude},${origin.longitude}'
        '->${dest.latitude},${dest.longitude}';
    if (key == _fareKey) return; // unchanged
    _fareKey = key;
    setState(() => _fareLoading = true);
    try {
      final est = await sl<MapsRepo>().route(origin: origin, destination: dest);
      if (!mounted) return;
      setState(() {
        _fare = est.fare;
        _distanceKm = est.distanceKm;
        _fareLoading = false;
      });
    } on ApiError {
      if (mounted) setState(() => _fareLoading = false);
    }
  }

  // ── Custom pickup via the existing map-pick screen ───────────────────────
  Future<void> _pickPickupOnMap() async {
    final picked = await context.push<LatLng>('/home/pick-on-map');
    if (picked == null || !mounted) return;
    String address = 'Pinned location';
    try {
      final geo = await sl<MapsRepo>().reverseGeocode(picked);
      if (geo.address != null && geo.address!.isNotEmpty) address = geo.address!;
    } on ApiError {
      // keep fallback label
    }
    if (!mounted) return;
    context.read<HomeCubit>().setPickup(picked, address);
  }

  Future<void> _requestRide(BuildContext context) async {
    final s = widget.state;
    if (_requesting) return;
    final origin = s.originCoords;
    if (origin == null) {
      _snack('Location is still loading');
      return;
    }
    final destCoords = s.selectedDestinationCoords;
    if (destCoords == null) {
      _snack('Please search or pick a destination');
      return;
    }

    setState(() => _requesting = true);
    try {
      final trip = await sl<TripRepo>().requestTrip(
        origin: GeoPoint(
          lat: origin.latitude,
          lng: origin.longitude,
          address: s.pickupAddress,
        ),
        destination: GeoPoint(
          lat: destCoords.latitude,
          lng: destCoords.longitude,
          address: s.selectedDestination,
        ),
      );
      if (!mounted) return;
      context.go('/trip/${trip.id}');
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.isConflict) {
        await _handleActiveTrip(context);
      } else if (e.isBalanceBlocked) {
        await _handleBalanceBlocked(context, e);
      } else {
        _snack(e.message, error: true);
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  /// Rider's wallet balance is negative (e.g. an unpaid cancellation fee) —
  /// the backend already refused the request (402); offer a direct path to
  /// recharge instead of a plain snackbar.
  Future<void> _handleBalanceBlocked(BuildContext context, ApiError e) async {
    final data = e.data;
    final balance = (data is Map && data['balance'] is num)
        ? (data['balance'] as num).toDouble()
        : null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Recharge required'),
        content: Text(
          balance != null
              ? 'Your wallet balance is EGP ${balance.toStringAsFixed(2)}. '
                  'Recharge to continue requesting trips.'
              : e.message,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push('/payment');
            },
            child: const Text('Recharge'),
          ),
        ],
      ),
    );
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.error : null,
      ),
    );
  }

  Future<void> _handleActiveTrip(BuildContext context) async {
    TripModel? active;
    try {
      active = await sl<TripRepo>().getActiveTrip();
    } catch (_) {/* fall through */}
    if (!mounted) return;

    if (active != null && active.id.isNotEmpty) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ongoing trip'),
          content: const Text(
              'You already have an active trip. Would you like to track it?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Stay here')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Go to trip')),
          ],
        ),
      );
      if (go == true && mounted) context.go('/trip/${active.id}');
    } else {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ongoing trip'),
          content: const Text(
              'You already have an active trip. Complete or cancel it first.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final hasCustomPickup = s.pickupCoords != null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.widthPct(20),
        context.heightPct(14),
        context.widthPct(20),
        context.heightPct(20),
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(context.widthPct(24))),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 12, spreadRadius: 2),
        ],
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: context.widthPct(40),
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: context.heightPct(16)),

            // ── Pickup field (tap to set on map, X to reset to GPS) ──
            _locationField(
              dotColor: AppColors.primary,
              label: s.pickupLabel,
              onTap: _pickPickupOnMap,
              onClear: hasCustomPickup
                  ? () => context.read<HomeCubit>().clearPickup()
                  : null,
            ),
            const Divider(height: 1),
            // ── Destination field (tap to re-search, X to clear) ──
            _locationField(
              dotColor: AppColors.error,
              label: s.selectedDestination ?? 'Where to?',
              onTap: () => context.push('/home/search/destination'),
              onClear: () => context.read<HomeCubit>().clearDestination(),
            ),

            SizedBox(height: context.heightPct(16)),

            // ── Fare + distance estimate ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Estimated fare',
                        style: AppTextStyles.bodyMedium(context)
                            .copyWith(color: AppColors.textSecondary)),
                    if (_distanceKm != null) ...[
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        '${_distanceKm!.toStringAsFixed(1)} km',
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
                if (_fareLoading)
                  const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else
                  Text(
                    _fare != null ? 'EGP ${_fare!.toStringAsFixed(2)}' : '—',
                    style: AppTextStyles.h3(context)
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            SizedBox(height: context.heightPct(16)),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.widthPct(50)),
                  ),
                ),
                // Disabled until a fare is actually known — no blind
                // confirms while the estimate is still loading/failed.
                onPressed: (_requesting || _fareLoading || _fare == null)
                    ? null
                    : () => _requestRide(context),
                child: _requesting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text('Confirm & Request Ride',
                        style: AppTextStyles.button(context).copyWith(
                            color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationField({
    required Color dotColor,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
        child: Row(
          children: [
            Icon(Icons.circle, color: dotColor, size: 12),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close,
                    color: AppColors.textSecondary, size: context.widthPct(20)),
              ),
          ],
        ),
      ),
    );
  }
}
