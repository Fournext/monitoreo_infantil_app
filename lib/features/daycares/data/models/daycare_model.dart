import '../../domain/entities/daycare.dart';

class DaycareModel extends Daycare {
  const DaycareModel({
    required super.code,
    required super.name,
    required super.address,
    required super.status,
  });

  factory DaycareModel.fromJson(Map<String, dynamic> json) {
    return DaycareModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'address': address,
      'status': status,
    };
  }

  factory DaycareModel.fromEntity(Daycare daycare) {
    return DaycareModel(
      code: daycare.code,
      name: daycare.name,
      address: daycare.address,
      status: daycare.status,
    );
  }
}
