import '../../domain/entities/daycare.dart';

class DaycareModel extends Daycare {
  const DaycareModel({
    required super.id,
    required super.code,
    required super.name,
    required super.address,
    required super.status,
    required super.createdAt,
  });

  factory DaycareModel.fromJson(Map<String, dynamic> json) {
    return DaycareModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : (json['createdAt'] != null 
              ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() 
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'address': address,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DaycareModel.fromEntity(Daycare daycare) {
    return DaycareModel(
      id: daycare.id,
      code: daycare.code,
      name: daycare.name,
      address: daycare.address,
      status: daycare.status,
      createdAt: daycare.createdAt,
    );
  }
}
