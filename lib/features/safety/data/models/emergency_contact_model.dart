/// A trusted contact the rider can notify in an emergency (kidnapping, unsafe
/// trip, medical issue, etc). Persisted locally on-device only — never sent to
/// the backend — via [EmergencyContactsRepo] + SharedPreferences.
class EmergencyContactModel {
  final String id;
  final String name;
  final String phone;
  final String relation;

  const EmergencyContactModel({
    required this.id,
    required this.name,
    required this.phone,
    this.relation = 'Trusted contact',
  });

  EmergencyContactModel copyWith({
    String? name,
    String? phone,
    String? relation,
  }) {
    return EmergencyContactModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
      };

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      relation: json['relation']?.toString() ?? 'Trusted contact',
    );
  }
}
