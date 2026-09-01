part of 'home_cubit.dart';

/// Saved-location create/update/delete plus the Set-Home / Set-Work
/// convenience wrappers.
extension HomeCubitSaved on HomeCubit {
  /// Create-or-update a saved location by [label] (e.g. 'home', 'work', or a
  /// custom label like 'gym'). Persists to the backend and refreshes state
  /// from the authoritative list it returns. Throws [ApiError] on failure so
  /// the UI can surface it.
  Future<void> saveLocation({
    required String label,
    required String address,
    required LatLng coords,
  }) async {
    final updated = await _mapsRepo.upsertSavedLocation(
      label: label.trim(),
      address: address,
      coordinates: coords,
    );
    _update(savedLocations: updated);
    await _cacheSaved(updated);
  }

  /// Deletes a saved location by label and refreshes state from the returned
  /// list. Throws [ApiError] on failure.
  Future<void> deleteLocation(String label) async {
    final updated = await _mapsRepo.deleteSavedLocation(label);
    _update(savedLocations: updated);
    await _cacheSaved(updated);
  }

  // Kept for the existing Set-Home / Set-Work search flows.
  Future<void> saveHomeAddress({
    required String address,
    required LatLng coords,
  }) =>
      saveLocation(label: 'home', address: address, coords: coords);

  Future<void> saveWorkAddress({
    required String address,
    required LatLng coords,
  }) =>
      saveLocation(label: 'work', address: address, coords: coords);
}
