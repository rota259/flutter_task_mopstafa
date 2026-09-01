import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/animated_fare_text.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/trip_bottom_sheet.dart';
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
    String address = AppLocalizations.of(context).pinnedLocation;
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
    // Confirm-action feedback for a meaningful commitment (booking a ride).
    HapticFeedback.mediumImpact();
    final origin = s.originCoords;
    if (origin == null) {
      _snack(AppLocalizations.of(context).bookingLocationLoading);
      return;
    }
    final destCoords = s.selectedDestinationCoords;
    if (destCoords == null) {
      _snack(AppLocalizations.of(context).bookingPickDestination);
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
        title: Text(AppLocalizations.of(context).bookingRechargeRequired),
        content: Text(
          balance != null
              ? '${AppLocalizations.of(context).bookingWalletBalance(balance.toStringAsFixed(2))}${AppLocalizations.of(context).bookingRechargeToContinue}'

              : e.message,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context).actionCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push('/payment');
            },
            child: Text(AppLocalizations.of(context).bookingRecharge),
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
          title: Text(AppLocalizations.of(context).bookingOngoingTrip),
          content: Text(
              AppLocalizations.of(context).bookingActiveTripTrack),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppLocalizations.of(context).bookingStayHere)),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppLocalizations.of(context).bookingGoToTrip)),
          ],
        ),
      );
      if (go == true && mounted) context.go('/trip/${active.id}');
    } else {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).bookingOngoingTrip),
          content: Text(
              AppLocalizations.of(context).bookingActiveTripComplete),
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
    final l10n = AppLocalizations.of(context);
    final hasCustomPickup = s.pickupCoords != null;
    final canRequest = !_requesting && !_fareLoading && _fare != null;

    return TripBottomSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Pickup field (tap to set on map, X to reset to GPS) ──
          _locationField(
            icon: Icons.my_location,
            dotColor: AppColors.primary,
            label: s.pickupLabel,
            onTap: _pickPickupOnMap,
            onClear: hasCustomPickup
                ? () => context.read<HomeCubit>().clearPickup()
                : null,
          ),
          Divider(height: 1, color: AppColors.grey100),
          // ── Destination field (tap to re-search, X to clear) ──
          _locationField(
            icon: Icons.location_on,
            dotColor: AppColors.error,
            label: s.selectedDestination ?? l10n.searchWhereTo,
            onTap: () => context.push('/home/search/destination'),
            onClear: () => context.read<HomeCubit>().clearDestination(),
          ),

          SizedBox(height: context.heightPct(18)),

          // ── Fare card — the dominant element on this sheet ──
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(18),
              vertical: context.heightPct(16),
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(context.widthPct(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.bookingEstimatedFare,
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary)),
                    SizedBox(height: context.heightPct(4)),
                    if (_fareLoading)
                      SizedBox(
                        height: context.fontPct(30),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    else if (_fare != null)
                      AnimatedFareText(
                        value: _fare!,
                        style: TextStyle(
                          fontSize: context.fontPct(30),
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          height: 1.0,
                        ),
                      )
                    else
                      Text('—',
                          style: TextStyle(
                            fontSize: context.fontPct(30),
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          )),
                  ],
                ),
                if (_distanceKm != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.route_outlined,
                          size: context.widthPct(16),
                          color: AppColors.textSecondary),
                      SizedBox(width: context.widthPct(4)),
                      Text(
                        '${_distanceKm!.toStringAsFixed(1)} km',
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SizedBox(height: context.heightPct(16)),

          PressableScale(
            enabled: canRequest,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.grey300,
                  padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.widthPct(50)),
                  ),
                ),
                // Disabled until a fare is actually known — no blind
                // confirms while the estimate is still loading/failed.
                onPressed: canRequest ? () => _requestRide(context) : null,
                child: _requesting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text(l10n.bookingConfirmRequest,
                        style: AppTextStyles.button(context).copyWith(
                            color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationField({
    required IconData icon,
    required Color dotColor,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.widthPct(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(7)),
              decoration: BoxDecoration(
                color: dotColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: dotColor, size: context.widthPct(16)),
            ),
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
