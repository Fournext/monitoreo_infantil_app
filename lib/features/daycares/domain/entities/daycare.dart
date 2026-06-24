class Daycare {
  final String id;
  final String code;
  final String name;
  final String address;
  final String status; // ACTIVE, INACTIVE, etc.
  final DateTime createdAt;

  const Daycare({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.status,
    required this.createdAt,
  });

  Daycare copyWith({
    String? id,
    String? code,
    String? name,
    String? address,
    String? status,
    DateTime? createdAt,
  }) {
    return Daycare(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
