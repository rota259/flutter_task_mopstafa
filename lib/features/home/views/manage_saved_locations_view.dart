import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/network/api_error.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

import '../../../core/widgets/shimmer_skeleton.dart';
import '../../../injection_container.dart';
import '../../trip/data/repos/maps_repo.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'widgets/save_location_sheet.dart';

part 'widgets/manage_saved_parts.dart';

/// Manage saved locations: view, add, re-pick coordinates, rename and delete.
/// Reuses the app-wide [HomeCubit] so changes reflect on the Where-To sheet
/// and destination search immediately, and persist across restarts (backend).
class ManageSavedLocationsView extends StatefulWidget {
  const ManageSavedLocationsView({super.key});

  @override
  State<ManageSavedLocationsView> createState() =>
      _ManageSavedLocationsViewState();
}

class _ManageSavedLocationsViewState extends State<ManageSavedLocationsView> {
  bool _busy = false;
  bool _initialLoading = true;

  @override
  void initState() {
    super.initState();
    // Refresh from backend so this screen is authoritative on open.
    context.read<HomeCubit>().loadSavedLocations().whenComplete(() {
      if (mounted) setState(() => _initialLoading = false);
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addOrRepick({SavedLocation? existing}) async {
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

    final cubit = context.read<HomeCubit>();
    if (existing != null) {
      // Re-pick keeps the same label, updates address + coordinates.
      await _run(() => cubit.saveLocation(
            label: existing.label,
            address: address,
            coords: picked,
          ));
      return;
    }

    final label = await showSaveLocationLabelSheet(context, address: address);
    if (label == null || !mounted) return;
    await _run(() =>
        cubit.saveLocation(label: label, address: address, coords: picked));
  }

  Future<void> _rename(SavedLocation loc) async {
    final controller = TextEditingController(text: loc.label);
    final newLabel = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).savedRenameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: AppLocalizations.of(context).savedLabel),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(context).actionCancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(AppLocalizations.of(context).actionSave),
          ),
        ],
      ),
    );
    if (newLabel == null || newLabel.isEmpty || newLabel == loc.label) return;
    if (!mounted) return;
    final cubit = context.read<HomeCubit>();
    // Create the renamed entry first, then drop the old one — an interrupted
    // rename never loses the location.
    await _run(() async {
      await cubit.saveLocation(
        label: newLabel,
        address: loc.address,
        coords: loc.coordinates,
      );
      await cubit.deleteLocation(loc.label);
    });
  }

  Future<void> _delete(SavedLocation loc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).savedDeleteTitle),
        content: Text(AppLocalizations.of(context).savedDeleteBody(_savedTitle(loc.label))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(context).actionCancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).savedDelete, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await _run(() => context.read<HomeCubit>().deleteLocation(loc.label));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.searchSavedPlaces, style: AppTextStyles.h2(context)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: _busy ? null : () => _addOrRepick(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(l10n.savedAdd, style: AppTextStyles.button(context)),
      ),
      body: _SavedLocationsBody(
        initialLoading: _initialLoading,
        busy: _busy,
        onRepick: (loc) => _addOrRepick(existing: loc),
        onRename: _rename,
        onDelete: _delete,
      ),
    );
  }
}
