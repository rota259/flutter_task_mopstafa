import '../../../../core/network/repository_base.dart';

/// Vehicle details for a driver. All fields optional/tolerant.
class VehicleInfo {
  final String? make;
  final String? model;
  final String? plate;
  final String? color;
  final String? year;

  const VehicleInfo({this.make, this.model, this.plate, this.color, this.year});

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      make: json.str(['make', 'brand']),
      model: json.str(['model']),
      // CONFIRM: plate key — guessing plate|plateNumber|licensePlate|number
      plate: json.str(['plate', 'plateNumber', 'licensePlate', 'number']),
      color: json.str(['color', 'colour']),
      year: json.str(['year']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (make != null) 'make': make,
    if (model != null) 'model': model,
    if (plate != null) 'plate': plate,
    if (color != null) 'color': color,
    if (year != null) 'year': year,
  };

  String get displayName =>
      [color, make, model].where((e) => e != null && e.isNotEmpty).join(' ');
}

/// The authenticated user. Tolerant to id/_id, role/type, nested vehicleInfo.
