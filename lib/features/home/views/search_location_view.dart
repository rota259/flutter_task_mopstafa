import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../injection_container.dart';
import '../../map/data/repos/places_repo.dart';
import '../../trip/data/repos/maps_repo.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'widgets/save_location_sheet.dart';

class SearchLocationView extends StatefulWidget {
  final String locationType;

  const SearchLocationView({super.key, required this.locationType});

  @override
  State<SearchLocationView> createState() => _SearchLocationViewState();
}

class _SearchLocationViewState extends State<SearchLocationView> {
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 400));

  List<PlaceSuggestion> _results = [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _searchUnavailable = false;

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() => _results = []);
      return;
    }

    setState(() {
      _isLoading = true;
      _searchUnavailable = false;
    });

    try {
      final near = context.read<HomeCubit>().state is HomeLoaded
          ? (context.read<HomeCubit>().state as HomeLoaded).currentLocationCoords
          : null;
      final results = await sl<PlacesRepo>().search(query, near: near);
      if (!mounted) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _results = [];
        _searchUnavailable = e.statusCode == 503;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onChanged(String val) {
    if (val.trim().length < 2) {
      _debouncer.cancel();
      setState(() => _results = []);
      return;
    }
    _debouncer.run(() => _search(val));
  }

  Future<void> _onSelected(PlaceSuggestion place) async {
    // TomTom search results already carry real coordinates — no separate
    // "details" round trip needed before saving/selecting.
    final name = place.placeName.isNotEmpty ? place.placeName : place.text;
    final coords = place.coordinates;

    setState(() => _isSaving = true);
    try {
      final cubit = context.read<HomeCubit>();
      if (widget.locationType == 'home') {
        await cubit.saveHomeAddress(address: name, coords: coords);
      } else if (widget.locationType == 'work') {
        await cubit.saveWorkAddress(address: name, coords: coords);
      } else {
        cubit.selectDestination(name, coords: coords);
      }
      if (mounted) context.pop();
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _pickOnMap() async {
    final picked = await context.push<LatLng>('/home/pick-on-map');
    if (picked == null || !mounted) return;

    String address = AppLocalizations.of(context).pinnedLocation;
    try {
      final geo = await sl<MapsRepo>().reverseGeocode(picked);
      if (geo.address != null && geo.address!.isNotEmpty) {
        address = geo.address!;
      }
    } on ApiError {
      // keep fallback label
    }
    if (!mounted) return;

    final cubit = context.read<HomeCubit>();
    if (widget.locationType == 'home') {
      await cubit.saveHomeAddress(address: address, coords: picked);
    } else if (widget.locationType == 'work') {
      await cubit.saveWorkAddress(address: address, coords: picked);
    } else {
      // Destination pick: offer to save the point under a label, then use it.
      final label = await showSaveLocationLabelSheet(context, address: address);
      if (label != null && mounted) {
        try {
          await cubit.saveLocation(label: label, address: address, coords: picked);
        } on ApiError catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(e.message)));
          }
        }
      }
      cubit.selectDestination(address, coords: picked);
    }
    if (mounted) context.pop();
  }

  void _onSavedTap(SavedLocation loc) {
    context.read<HomeCubit>().selectDestination(
          loc.address,
          coords: loc.coordinates,
        );
    context.pop();
  }

  String _labelTitle(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return 'Home';
      case 'work':
        return 'Work';
      default:
        return label[0].toUpperCase() + label.substring(1);
    }
  }

  IconData _labelIcon(String label) {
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
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String title = l10n.searchWhereTo;
    if (widget.locationType == 'home') title = l10n.searchSetHomeAddress;
    if (widget.locationType == 'work') title = l10n.searchSetWorkAddress;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title, style: AppTextStyles.h2(context)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: EdgeInsets.all(context.widthPct(16)),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onChanged,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon:
                        Icon(Icons.search, color: AppColors.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _results = []);
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.grey100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.widthPct(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Pick on map button — available for destination, home and work.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(Icons.map_outlined, color: AppColors.primary),
                  ),
                  title: Text(l10n.searchPickOnMap,
                      style: AppTextStyles.bodyLarge(context)
                          .copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text(l10n.searchPickOnMapSubtitle,
                      style: AppTextStyles.bodySmall(context)),
                  onTap: _pickOnMap,
                ),
              ),

              // Saved-location quick-select (destination only). Shown while the
              // rider hasn't started typing, so it complements — not clutters —
              // live search results.
              if (widget.locationType == 'destination' && _results.isEmpty)
                BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    final saved = state is HomeLoaded
                        ? state.savedLocations
                        : const <SavedLocation>[];
                    if (saved.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(context.widthPct(16), 0,
                              context.widthPct(16), context.heightPct(4)),
                          child: Text(l10n.searchSavedPlaces,
                              style: AppTextStyles.bodySmall(context).copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                              )),
                        ),
                        ...saved.map(
                          (loc) => ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.1),
                              child: Icon(_labelIcon(loc.label),
                                  color: AppColors.primary),
                            ),
                            title: Text(_labelTitle(loc.label),
                                style: AppTextStyles.bodyLarge(context)
                                    .copyWith(fontWeight: FontWeight.bold)),
                            subtitle: Text(loc.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall(context)),
                            onTap: () => _onSavedTap(loc),
                          ),
                        ),
                        Divider(color: AppColors.grey200, height: 1),
                      ],
                    );
                  },
                ),

              if (_isLoading) LinearProgressIndicator(color: AppColors.primary),

              Expanded(
                child: _searchUnavailable
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.searchUnavailable,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium(context)
                                .copyWith(color: AppColors.grey500),
                          ),
                        ),
                      )
                    : _results.isEmpty && !_isLoading
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l10n.searchPrompt,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(color: AppColors.grey500),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _results.length,
                            itemBuilder: (context, i) {
                              final place = _results[i];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.grey200,
                                  child: Icon(
                                    Icons.location_on,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                title: Text(
                                  place.text.isNotEmpty
                                      ? place.text
                                      : place.placeName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyLarge(context)
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  place.placeName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall(context),
                                ),
                                onTap: () => _onSelected(place),
                              );
                            },
                          ),
              ),
            ],
          ),
          if (_isSaving)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
