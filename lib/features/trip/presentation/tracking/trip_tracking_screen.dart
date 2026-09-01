import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'package:url_launcher/url_launcher_string.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/map_tile_config.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/animated_fare_text.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/trip_bottom_sheet.dart';
import '../../../chat/views/open_chat.dart';
import '../../data/models/trip_models.dart';
import 'trip_tracking_cubit.dart';
import 'trip_tracking_state.dart';

/// Single live trip-tracking screen. One map + one status-driven bottom card.
/// Sections switch by trip status; polling is paused while backgrounded.
class TripTrackingScreen extends StatefulWidget {
  const TripTrackingScreen({super.key});

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

class _TripTrackingScreenState extends State<TripTrackingScreen>
    with WidgetsBindingObserver {
  final _mapController = MapController();
  final _commentController = TextEditingController();
  int _rating = 5;
  String? _lastFitKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _commentController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<TripTrackingCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.resume();
    } else {
      cubit.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TripTrackingCubit, TripTrackingState>(
        builder: (context, state) {
          if (state.loadingInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          _fitCamera(state);
          return Stack(
            children: [
              _buildMap(state),
              if (state.error != null) _errorBanner(state.error!),
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildPanel(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Map ────────────────────────────────────────────────────────────────
  List<LatLng> _routeLine(TripTrackingState s) {
    final route = s.trip?.routePoints ?? const <LatLng>[];
    if (route.isNotEmpty) return route;
    return [
      if (s.trip?.origin != null) s.trip!.origin!.latLng,
      if (s.trip?.destination != null) s.trip!.destination!.latLng,
    ];
  }

  /// Fit the map to show pickup, destination and (if present) the driver.
  void _fitCamera(TripTrackingState s) {
    final pts = <LatLng>[
      if (s.trip?.origin != null) s.trip!.origin!.latLng,
      if (s.trip?.destination != null) s.trip!.destination!.latLng,
      if (s.driverLocation != null) s.driverLocation!,
    ];
    if (pts.isEmpty) return;
    final key = pts
        .map((p) => '${p.latitude.toStringAsFixed(4)},'
            '${p.longitude.toStringAsFixed(4)}')
        .join('|');
    if (key == _lastFitKey) return;
    _lastFitKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        if (pts.length == 1) {
          _mapController.move(pts.first, AppConstants.initialMapZoom);
        } else {
          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(pts),
              padding: const EdgeInsets.fromLTRB(60, 80, 60, 320),
            ),
          );
        }
      } catch (_) {}
    });
  }

  Widget _buildMap(TripTrackingState state) {
    final origin = state.trip?.origin?.latLng;
    final dest = state.trip?.destination?.latLng;
    final driverLoc = state.driverLocation;
    final center = origin ?? dest ?? const LatLng(30.0444, 31.2357);
    final line = _routeLine(state);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: AppConstants.initialMapZoom,
        minZoom: AppConstants.minZoom,
        maxZoom: AppConstants.maxZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: MapTileConfig.tileUrlTemplate,
          subdomains: MapTileConfig.subdomains,
          userAgentPackageName: MapTileConfig.userAgentPackageName,
        ),
        if (line.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: line,
                strokeWidth: 6,
                color: AppColors.primary,
                borderStrokeWidth: 2.5,
                borderColor: Colors.white.withValues(alpha: 0.95),
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (origin != null)
              _dotMarker(origin, AppColors.primary),
            if (dest != null)
              _pinMarker(dest, AppColors.darkRed),
            if (driverLoc != null) _driverMarker(driverLoc),
          ],
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              MapTileConfig.osmAttribution,
              onTap: () => launchUrlString(MapTileConfig.osmAttributionUrl),
            ),
          ],
        ),
      ],
    );
  }

  /// Pickup: a filled dot with a white ring, centred on the coordinate.
  Marker _dotMarker(LatLng point, Color color) => Marker(
        point: point,
        width: 26,
        height: 26,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
        ),
      );

  /// Destination: a teardrop pin whose tip (bottom-centre) sits on the point.
  Marker _pinMarker(LatLng point, Color color) => Marker(
        point: point,
        width: 40,
        height: 48,
        alignment: Alignment.bottomCenter,
        child: Icon(Icons.location_on, color: color, size: 44),
      );

  /// Driver: a clean vehicle badge with a shadow so it reads as the car,
  /// distinct from the pickup/destination pins. (Heading-based rotation needs
  /// a bearing the trip state doesn't yet expose — see report.)
  Marker _driverMarker(LatLng point) => Marker(
        point: point,
        width: 40,
        height: 40,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
          child: const Icon(Icons.local_taxi_rounded, color: Colors.white, size: 22),
        ),
      );

  // ── Status panel ─────────────────────────────────────────────────────────
  Widget _buildPanel(BuildContext context, TripTrackingState state) {
    final child = switch (state.status) {
      TripStatus.requested => _requestedPanel(context, state),
      TripStatus.accepted => _acceptedPanel(context, state),
      TripStatus.inProgress => _inProgressPanel(context, state),
      TripStatus.completed => _completedPanel(context, state),
      TripStatus.cancelled => _cancelledPanel(context, state),
      TripStatus.unknown => _requestedPanel(context, state),
    };

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      child: TripBottomSheet(
        padding: EdgeInsets.fromLTRB(
          context.widthPct(20),
          context.heightPct(14),
          context.widthPct(20),
          context.heightPct(20),
        ),
        child: SingleChildScrollView(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(state.status),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  // Shared trip summary: pickup, destination, fare.
  Widget _tripSummary(BuildContext context, TripTrackingState state) {
    final t = state.trip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _addrRow(context, Icons.my_location, AppColors.primary,
            t?.origin?.address ?? AppLocalizations.of(context).tripPickup),
        SizedBox(height: context.heightPct(8)),
        _addrRow(context, Icons.location_on, AppColors.darkRed,
            t?.destination?.address ?? AppLocalizations.of(context).tripDestination),
        if (t?.distanceKm != null || t?.fare != null) ...[
          SizedBox(height: context.heightPct(14)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(14),
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(context.widthPct(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (t?.fare != null)
                  AnimatedFareText(
                    value: t!.fare!,
                    style: TextStyle(
                      fontSize: context.fontPct(26),
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                if (t?.distanceKm != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.route_outlined,
                          size: context.widthPct(16),
                          color: AppColors.textSecondary),
                      SizedBox(width: context.widthPct(4)),
                      Text('${t!.distanceKm!.toStringAsFixed(1)} km',
                          style: AppTextStyles.bodySmall(context)
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _addrRow(BuildContext context, IconData icon, Color color, String text) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(6)),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: context.widthPct(14)),
          ),
          SizedBox(width: context.widthPct(10)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: context.heightPct(3)),
              child: Text(text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium(context)),
            ),
          ),
        ],
      );

  Widget _primaryButton(
    BuildContext context, {
    required String label,
    required VoidCallback? onPressed,
    bool busy = false,
  }) {
    return PressableScale(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.grey300,
            elevation: 0,
            padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: onPressed,
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.2, color: Colors.white))
              : Text(label,
                  style: AppTextStyles.button(context)
                      .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _outlinedButton(
    BuildContext context, {
    required String label,
    required VoidCallback? onPressed,
  }) {
    return PressableScale(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(color: AppColors.grey300),
            padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: onPressed,
          child: Text(label,
              style: AppTextStyles.button(context)
                  .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _requestedPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tripSummary(context, state),
        SizedBox(height: context.heightPct(20)),
        if (state.searchTimedOut) ...[
          Icon(Icons.search_off_rounded, size: context.widthPct(36), color: AppColors.darkRed),
          SizedBox(height: context.heightPct(8)),
          Text(AppLocalizations.of(context).tripNoDriversNearby,
              textAlign: TextAlign.center,
              style: AppTextStyles.h3(context)),
          SizedBox(height: context.heightPct(16)),
          Row(
            children: [
              Expanded(
                child: _outlinedButton(
                  context,
                  label: AppLocalizations.of(context).actionCancel,
                  onPressed:
                      state.actionInFlight ? null : () => _confirmCancel(context),
                ),
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: _primaryButton(
                  context,
                  label: AppLocalizations.of(context).tripKeepSearching,
                  onPressed: state.actionInFlight
                      ? null
                      : () => context.read<TripTrackingCubit>().retry(),
                ),
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              _SearchPulseIcon(size: context.widthPct(38)),
              SizedBox(width: context.widthPct(14)),
              Expanded(
                child: Text(AppLocalizations.of(context).tripLookingForDriver,
                    style: AppTextStyles.h3(context)),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(18)),
          _outlinedButton(
            context,
            label: AppLocalizations.of(context).tripCancelRequest,
            onPressed: state.actionInFlight ? null : () => _confirmCancel(context),
          ),
        ],
      ],
    );
  }

  Widget _acceptedPanel(BuildContext context, TripTrackingState state) {
    final driver = state.driver;
    final pin = state.trip?.pin;
    final eta = state.etaMinutes;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(AppLocalizations.of(context).tripDriverOnWay, style: AppTextStyles.h3(context)),
            ),
            _chatButton(context, state),
            if (eta != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(10),
                  vertical: context.heightPct(6),
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.widthPct(20)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: context.widthPct(14), color: AppColors.primary),
                    SizedBox(width: context.widthPct(4)),
                    // ETA is an estimate (driver→pickup distance), not backend ETA.
                    Text('~$eta min',
                        style: AppTextStyles.bodySmall(context).copyWith(
                            color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
        SizedBox(height: context.heightPct(14)),
        Container(
          padding: EdgeInsets.all(context.widthPct(12)),
          decoration: BoxDecoration(
            color: AppColors.grey50,
            borderRadius: BorderRadius.circular(context.widthPct(14)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: context.widthPct(24),
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Icon(Icons.person, color: AppColors.primary),
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(driver?.name ?? 'Your driver',
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                    if (driver != null && driver.vehicleLabel.isNotEmpty)
                      Text(driver.vehicleLabel,
                          style: AppTextStyles.bodySmall(context)),
                    if (driver?.plate != null && driver!.plate!.isNotEmpty)
                      Text(AppLocalizations.of(context).tripPlate(driver.plate ?? ''),
                          style: AppTextStyles.bodySmall(context)),
                  ],
                ),
              ),
              if (driver?.rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded,
                        color: AppColors.warning, size: context.widthPct(18)),
                    Text(driver!.rating!.toStringAsFixed(1),
                        style: AppTextStyles.bodyMedium(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
            ],
          ),
        ),
        SizedBox(height: context.heightPct(16)),
        if (pin != null && pin.isNotEmpty)
          _PulsingPinCard(pin: pin),
        SizedBox(height: context.heightPct(16)),
        _outlinedButton(
          context,
          label: AppLocalizations.of(context).tripCancelTrip,
          onPressed: state.actionInFlight ? null : () => _confirmCancel(context),
        ),
      ],
    );
  }

  /// Chat entry point — available once a driver is matched.
  Widget _chatButton(BuildContext context, TripTrackingState state) {
    if (state.driver == null) return const SizedBox.shrink();
    final tripId = context.read<TripTrackingCubit>().tripId;
    return IconButton(
      tooltip: 'Chat',
      icon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
      onPressed: () => openTripChat(
        context,
        tripId: tripId,
        otherName: state.driver?.name ?? AppLocalizations.of(context).tripDriver,
      ),
    );
  }

  Widget _inProgressPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(8)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.navigation_rounded,
                  color: AppColors.primary, size: context.widthPct(20)),
            ),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: Text(AppLocalizations.of(context).tripOnTheWay,
                  style: AppTextStyles.h3(context)),
            ),
            _chatButton(context, state),
          ],
        ),
        SizedBox(height: context.heightPct(14)),
        _addrRow(context, Icons.location_on, AppColors.darkRed,
            state.trip?.destination?.address ?? AppLocalizations.of(context).tripDestination),
      ],
    );
  }

  Widget _completedPanel(BuildContext context, TripTrackingState state) {
    if (state.rated) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: context.widthPct(44)),
          SizedBox(height: context.heightPct(10)),
          Text(AppLocalizations.of(context).tripThanksFeedback, style: AppTextStyles.h3(context)),
          SizedBox(height: context.heightPct(16)),
          _primaryButton(context,
              label: AppLocalizations.of(context).actionDone, onPressed: () => context.go('/home')),
        ],
      );
    }
    final fare = state.trip?.fare;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppLocalizations.of(context).tripCompleted, style: AppTextStyles.h3(context)),
        if (fare != null) ...[
          SizedBox(height: context.heightPct(8)),
          AnimatedFareText(
            value: fare,
            style: TextStyle(
              fontSize: context.fontPct(28),
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
        SizedBox(height: context.heightPct(18)),
        Text(AppLocalizations.of(context).tripRateYourDriver, style: AppTextStyles.bodyLarge(context)),
        SizedBox(height: context.heightPct(8)),
        Center(
          child: RatingBar.builder(
            initialRating: _rating.toDouble(),
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemBuilder: (context, index) =>
                Icon(Icons.star_rounded, color: AppColors.warning),
            onRatingUpdate: (v) => _rating = v.toInt(),
          ),
        ),
        SizedBox(height: context.heightPct(14)),
        TextField(
          controller: _commentController,
          style: AppTextStyles.bodyMedium(context),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).tripAddComment,
            hintStyle: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.grey50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.widthPct(12)),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        SizedBox(height: context.heightPct(16)),
        _primaryButton(
          context,
          label: AppLocalizations.of(context).tripSubmitRating,
          busy: state.actionInFlight,
          onPressed: state.actionInFlight
              ? null
              : () => context.read<TripTrackingCubit>().rate(
                    rating: _rating,
                    comment: _commentController.text.trim().isEmpty
                        ? null
                        : _commentController.text.trim(),
                  ),
        ),
      ],
    );
  }

  Widget _cancelledPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: EdgeInsets.all(context.widthPct(14)),
            decoration: BoxDecoration(
              color: AppColors.darkRed.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close_rounded, color: AppColors.darkRed, size: context.widthPct(32)),
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        Text(AppLocalizations.of(context).tripCancelled,
            textAlign: TextAlign.center, style: AppTextStyles.h3(context)),
        if (state.trip?.cancelReason != null) ...[
          SizedBox(height: context.heightPct(6)),
          Text(AppLocalizations.of(context).tripCancelReason(state.trip!.cancelReason ?? ''),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary)),
        ],
        SizedBox(height: context.heightPct(18)),
        _primaryButton(context,
            label: AppLocalizations.of(context).tripBackToHome, onPressed: () => context.go('/home')),
      ],
    );
  }

  Widget _errorBanner(String message) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 12,
        right: 12,
        child: Material(
          color: AppColors.darkRed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(message,
                      style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> _confirmCancel(BuildContext context) async {
    final cubit = context.read<TripTrackingCubit>();
    final reason = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => TripBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: EdgeInsets.all(ctx.widthPct(14)),
                decoration: BoxDecoration(
                  color: AppColors.darkRed.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.report_gmailerrorred_rounded,
                    color: AppColors.darkRed, size: ctx.widthPct(30)),
              ),
            ),
            SizedBox(height: ctx.heightPct(14)),
            Text(AppLocalizations.of(context).tripCancelTripQ,
                textAlign: TextAlign.center, style: AppTextStyles.h3(ctx)),
            SizedBox(height: ctx.heightPct(8)),
            Text(
              AppLocalizations.of(context).tripCancelConfirmBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(ctx)
                  .copyWith(color: AppColors.textSecondary),
            ),
            SizedBox(height: ctx.heightPct(20)),
            PressableScale(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkRed,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: ctx.heightPct(15)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(ctx.widthPct(50)),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx, 'Cancelled by rider'),
                  child: Text(AppLocalizations.of(context).tripYesCancel,
                      style: AppTextStyles.button(ctx)
                          .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            SizedBox(height: ctx.heightPct(10)),
            PressableScale(
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: ctx.heightPct(15)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(AppLocalizations.of(context).tripNoKeepIt,
                      style: AppTextStyles.button(ctx)
                          .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (reason != null) {
      // Confirm-action feedback on an irreversible cancel.
      HapticFeedback.mediumImpact();
      cubit.cancel(reason: reason);
    }
  }
}

/// Soft breathing pulse behind the "looking for a driver" spinner — same
/// technique as the Safety screen's SOS pulse icon, reused here for a
/// consistent animated-searching language across the app.
class _SearchPulseIcon extends StatefulWidget {
  final double size;
  const _SearchPulseIcon({required this.size});

  @override
  State<_SearchPulseIcon> createState() => _SearchPulseIconState();
}

class _SearchPulseIconState extends State<_SearchPulseIcon>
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
class _PulsingPinCard extends StatefulWidget {
  final String pin;
  const _PulsingPinCard({required this.pin});

  @override
  State<_PulsingPinCard> createState() => _PulsingPinCardState();
}

class _PulsingPinCardState extends State<_PulsingPinCard>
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
