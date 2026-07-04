class Daycare {
  final String code;
  final String name;
  final String address;
  final String status;

  const Daycare({
    required this.code,
    required this.name,
    required this.address,
    required this.status,
  });

  Daycare copyWith({
    String? code,
    String? name,
    String? address,
    String? status,
  }) {
    return Daycare(
      code: code ?? this.code,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }
}
