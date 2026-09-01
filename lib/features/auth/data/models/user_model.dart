import '../../../../core/network/repository_base.dart';
import 'user_role.dart';
import 'vehicle_info.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;

  // Driver-only (null for riders).
  final String? licenseNumber;
  final VehicleInfo? vehicleInfo;
  final double? rating;
  final int? totalRatings;
  final int? totalTrips;
  final bool? isAvailable;
  final String? photoUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.licenseNumber,
    this.vehicleInfo,
    this.rating,
    this.totalRatings,
    this.totalTrips,
    this.isAvailable,
    this.photoUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final vehicle = json.mapField(['vehicleInfo', 'vehicle', 'car']);
    return UserModel(
      id: json.str(['id', '_id', 'userId', 'uid']) ?? '',
      name: json.str(['name', 'fullName', 'username']) ?? '',
      email: json.str(['email']) ?? '',
      phone: json.str(['phone', 'phoneNumber', 'mobile']) ?? '',
      role: roleFromString(json.str(['role', 'type', 'userType'])),
      licenseNumber: json.str(['licenseNumber', 'license', 'licenseNo']),
      vehicleInfo: vehicle != null ? VehicleInfo.fromJson(vehicle) : null,
      rating: json.dbl(['rating', 'averageRating', 'ratingAvg']),
      totalRatings: json.integer(['totalRatings', 'total_ratings']),
      totalTrips: json.integer(['totalTrips', 'total_trips', 'trips']),
      isAvailable: json.boolean(['isAvailable', 'available', 'online']),
      photoUrl: json.str([
        'photoUrl',
        'profilePhoto',
        'photo',
        'avatar',
        'profileImage',
      ]),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    double? rating,
    int? totalRatings,
    int? totalTrips,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role,
      licenseNumber: licenseNumber,
      vehicleInfo: vehicleInfo,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      totalTrips: totalTrips ?? this.totalTrips,
      isAvailable: isAvailable,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'role': role.name,
    if (licenseNumber != null) 'licenseNumber': licenseNumber,
    if (vehicleInfo != null) 'vehicleInfo': vehicleInfo!.toJson(),
    if (rating != null) 'rating': rating,
    if (totalRatings != null) 'totalRatings': totalRatings,
    if (totalTrips != null) 'totalTrips': totalTrips,
    if (isAvailable != null) 'isAvailable': isAvailable,
    if (photoUrl != null) 'photoUrl': photoUrl,
  };

  bool get isDriver => role == UserRole.driver;
}

/// Result of login/register: a token + the user. Both responses are tolerant
/// because the wrapping shape is unconfirmed (top-level vs `data`-wrapped).
