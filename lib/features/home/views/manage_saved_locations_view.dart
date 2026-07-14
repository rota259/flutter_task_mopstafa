import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/network/api_error.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/shimmer_skeleton.dart';
import '../../../injection_container.dart';
import '../../trip/data/repos/maps_repo.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'widgets/save_location_sheet.dart';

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

    String address = 'Pinned location';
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
        title: const Text('Rename location'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Label'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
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
        title: const Text('Delete location?'),
        content: Text('Remove "${_title(loc.label)}" from your saved places?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await _run(() => context.read<HomeCubit>().deleteLocation(loc.label));
  }

  String _title(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return 'Home';
      case 'work':
        return 'Work';
      default:
        return label.isEmpty
            ? label
            : label[0].toUpperCase() + label.substring(1);
    }
  }

  IconData _icon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'work':
        return Icons.work_outline;
      default:
        return Icons.push_pin_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Saved places', style: AppTextStyles.h2(context)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: _busy ? null : () => _addOrRepick(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add', style: AppTextStyles.button(context)),
      ),
      body: Stack(
        children: [
          BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              final saved = state is HomeLoaded
                  ? state.savedLocations
                  : const <SavedLocation>[];
              if (saved.isEmpty && _initialLoading) {
                return const SkeletonList(itemCount: 4);
              }
              if (saved.isEmpty) {
                return EmptyState(
                  icon: Icons.location_off_outlined,
                  title: 'No saved places yet',
                  message:
                      'Add your Home, Work or any place you visit often for '
                      'quicker trip booking.',
                );
              }
              return ListView.separated(
                padding: EdgeInsets.symmetric(
                  vertical: context.heightPct(8),
                  horizontal: context.widthPct(8),
                ),
                itemCount: saved.length,
                separatorBuilder: (context, index) =>
                    Divider(color: AppColors.grey200, height: 1),
                itemBuilder: (context, i) {
                  final loc = saved[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(_icon(loc.label), color: AppColors.primary),
                    ),
                    title: Text(_title(loc.label),
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                    subtitle: Text(loc.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(context)),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'repick') _addOrRepick(existing: loc);
                        if (v == 'rename') _rename(loc);
                        if (v == 'delete') _delete(loc);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                            value: 'repick', child: Text('Change location')),
                        PopupMenuItem(value: 'rename', child: Text('Rename')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          if (_busy)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
