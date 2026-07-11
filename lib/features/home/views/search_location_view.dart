import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/search_session_token.dart';
import '../../../injection_container.dart';
import '../../map/data/repos/places_repo.dart';
import '../../trip/data/repos/maps_repo.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class SearchLocationView extends StatefulWidget {
  final String locationType;

  const SearchLocationView({super.key, required this.locationType});

  @override
  State<SearchLocationView> createState() => _SearchLocationViewState();
}

class _SearchLocationViewState extends State<SearchLocationView> {
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 400));
  final _sessionToken = SearchSessionToken();

  List<PlaceSuggestion> _results = [];
  bool _isLoading = false;
  bool _isResolving = false;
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
      final results = await sl<PlacesRepo>().autocomplete(
        query,
        _sessionToken.value,
        near: near,
      );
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
    setState(() => _isResolving = true);
    try {
      final details = await sl<PlacesRepo>().details(
        place.placeId,
        _sessionToken.value,
      );
      if (!mounted) return;

      final name = details.address.isNotEmpty ? details.address : place.fullText;
      final coords = details.coordinates;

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
      setState(() => _isResolving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      // Billing session ends with this Details call.
      _sessionToken.next();
    }
  }

  Future<void> _pickOnMap() async {
    final picked = await context.push<LatLng>('/home/pick-on-map');
    if (picked == null || !mounted) return;

    String address = 'Pinned location';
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
      cubit.selectDestination(address, coords: picked);
    }
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Where to?';
    if (widget.locationType == 'home') title = 'Set Home Address';
    if (widget.locationType == 'work') title = 'Set Work Address';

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
                    hintText: 'Search places in Egypt…',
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
                  title: Text('Pick on map',
                      style: AppTextStyles.bodyLarge(context)
                          .copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text('Tap to choose a location on the map',
                      style: AppTextStyles.bodySmall(context)),
                  onTap: _pickOnMap,
                ),
              ),

              if (_isLoading) LinearProgressIndicator(color: AppColors.primary),

              Expanded(
                child: _searchUnavailable
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Search is temporarily unavailable. Please try again shortly.',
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
                                'Search for a city, street, or landmark in Egypt.',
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
                                  place.mainText.isNotEmpty
                                      ? place.mainText
                                      : place.fullText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyLarge(context)
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  place.secondaryText,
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
          if (_isResolving)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
