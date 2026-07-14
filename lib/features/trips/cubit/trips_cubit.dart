import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_error.dart';
import '../../../core/services/local_cache.dart';
import '../data/models/trip_model.dart';
import '../data/repos/trips_repo.dart';
import 'trips_state.dart';

class TripsCubit extends Cubit<TripsState> {
  final TripsRepo _repo;
  final LocalCache _cache;

  static const _cacheKey = 'trip_history';

  TripsCubit(this._repo, this._cache) : super(TripsInitial());

  /// Stale-while-revalidate: emit cached trips instantly (no spinner), then
  /// refresh from the backend and update. Only shows the loading state when
  /// there's nothing cached to display.
  Future<void> loadTrips() async {
    final cached = _cache.readList(_cacheKey).map(TripModel.fromCache).toList();
    if (cached.isNotEmpty) {
      emit(TripsLoaded(cached));
    } else {
      emit(TripsLoading());
    }

    try {
      final trips = await _repo.getTripHistory(limit: 50);
      emit(TripsLoaded(trips));
      await _cache.write(_cacheKey, trips.map((t) => t.toJson()).toList());
    } on ApiError catch (e) {
      // Keep showing cached trips on failure; only surface the error when we
      // have nothing to show.
      if (cached.isEmpty) emit(TripsError(e.message));
    } catch (e) {
      if (cached.isEmpty) emit(TripsError('Failed to load trips: $e'));
    }
  }
}
