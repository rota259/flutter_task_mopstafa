/// Trip lifecycle. Server statuses are UNCONFIRMED — the contract assumes:
///   requested → accepted → in_progress → completed | cancelled
/// [tripStatusFromString] accepts common variants and flags unknown ones.
enum TripStatus {
  requested,
  accepted,
  inProgress,
  completed,
  cancelled,
  unknown,
}

TripStatus tripStatusFromString(String? value) {
  switch (value?.toLowerCase().trim().replaceAll('-', '_')) {
    case 'requested':
    case 'pending':
    case 'searching':
    case 'matching':
    case 'created':
      return TripStatus.requested;
    case 'accepted':
    case 'matched':
    case 'assigned':
    case 'driver_assigned':
    case 'driver_en_route':
    case 'arrived':
      return TripStatus.accepted;
    case 'in_progress':
    case 'inprogress':
    case 'started':
    case 'ongoing':
    case 'on_trip':
      return TripStatus.inProgress;
    case 'completed':
    case 'complete':
    case 'finished':
    case 'done':
      return TripStatus.completed;
    case 'cancelled':
    case 'canceled':
    case 'declined':
    case 'rejected':
      return TripStatus.cancelled;
    default:
      return TripStatus.unknown;
  }
}
