part of 'trip_model.dart';

/// Builds a [TripModel] from the tolerant backend trip shape.
TripModel _tripModelFromJson(Map<String, dynamic> json) {
    // A single-trip response wraps as { data: { trip: {...} } }; history list
    // items are already bare trip objects (none of these keys present).
    final map = json.mapField(['data.trip', 'trip', 'data']) ?? json;

    // origin/destination may be nested objects with an address.
    String addr(List<String> keys, String fallback) {
      final v = map.pick(keys);
      if (v is Map) {
        final m = Map<String, dynamic>.from(v);
        return m.str(['address', 'name', 'label']) ?? fallback;
      }
      return v?.toString() ?? fallback;
    }

    // fare may be a flat number or an object { total, ... }.
    double price = map.dbl(['fare', 'price', 'cost', 'amount']) ?? 0;
    final fareObj = map.mapField(['fare']);
    if (fareObj != null) {
      price = fareObj.dbl(['total', 'amount', 'totalFare']) ?? price;
    }

    // Populated participant objects: { fullName, rating, ... }.
    String? driverName;
    double? driverRating;
    final driverObj = map.mapField(['driver']);
    if (driverObj != null) {
      driverName = driverObj.str(['fullName', 'name']);
      driverRating = driverObj.dbl(['rating']);
    }
    String? riderName;
    double? riderRating;
    final riderObj = map.mapField(['rider', 'user']);
    if (riderObj != null) {
      riderName = riderObj.str(['fullName', 'name']);
      riderRating = riderObj.dbl(['rating']);
    }

    // Parse a timestamp into date + time, if present.
    String date = '';
    String time = '';
    final ts = map.str(
        ['completedAt', 'createdAt', 'created_at', 'date', 'requestedAt']);
    if (ts != null) {
      final parsed = DateTime.tryParse(ts);
      if (parsed != null) {
        final l = parsed.toLocal();
        date = '${l.year}-${_pad(l.month)}-${_pad(l.day)}';
        time = '${_pad(l.hour)}:${_pad(l.minute)}';
      } else {
        date = ts;
      }
    }

    return TripModel(
      id: map.str(['id', '_id', 'tripId']) ?? '',
      date: date,
      time: time,
      pickup: addr(['origin', 'pickup', 'from'], 'Pickup'),
      dropoff: addr(['destination', 'dropoff', 'to'], 'Destination'),
      price: price,
      status: map.str(['status', 'state']) ?? '',
      distanceKm: map.dbl(['distanceKm', 'distance_km', 'distance']),
      driverName: driverName,
      driverRating: driverRating,
      riderName: riderName,
      riderRating: riderRating,
    );
}

String _pad(int n) => n.toString().padLeft(2, '0');
