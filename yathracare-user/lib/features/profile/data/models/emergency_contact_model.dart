class UserEmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;
  final bool isPrimary;

  const UserEmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    this.isPrimary = false,
  });

  UserEmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? relation,
    bool? isPrimary,
  }) {
    return UserEmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  factory UserEmergencyContact.fromJson(Map<String, dynamic> json) {
    return UserEmergencyContact(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      relation: json['relation']?.toString() ?? json['relationship']?.toString() ?? '',
      isPrimary: json['is_primary'] == true ||
          json['is_primary'] == 1 ||
          json['is_primary'] == '1',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'relation': relation,
    'is_primary': isPrimary,
  };
}
