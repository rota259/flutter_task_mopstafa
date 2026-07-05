import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_error.dart';
import '../data/repos/trips_repo.dart';
import 'trips_state.dart';

class TripsCubit extends Cubit<TripsState> {
  final TripsRepo _repo;

  TripsCubit(this._repo) : super(TripsInitial());

  Future<void> loadTrips() async {
    emit(TripsLoading());
    try {
      final trips = await _repo.getTripHistory(limit: 50);
      emit(TripsLoaded(trips));
    } on ApiError catch (e) {
      // Surface the real reason instead of a generic string, so failures are
      // visible (and debuggable) rather than silently swallowed.
      emit(TripsError(e.message));
    } catch (e) {
      emit(TripsError('Failed to load trips: $e'));
    }
  }
}
