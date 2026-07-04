import '../../domain/entities/guardian.dart';

class GuardianModel extends Guardian {
  const GuardianModel({
    required super.id,
    required super.code,
    required super.fullName,
    super.phone,
    super.email,
    required super.status,
    required super.mustChangePin,
  });

  factory GuardianModel.fromJson(Map<String, dynamic> json) {
    return GuardianModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      phone: json['phone'],
      email: json['email'],
      status: json['status'] ?? 'ACTIVE',
      mustChangePin: json['must_change_pin'] ?? json['mustChangePin'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'status': status,
      'must_change_pin': mustChangePin,
    };
  }
}
