class Guardian {
  final String id;
  final String code;
  final String fullName;
  final String? phone;
  final String? email;
  final String status;
  final bool mustChangePin;

  const Guardian({
    required this.id,
    required this.code,
    required this.fullName,
    this.phone,
    this.email,
    required this.status,
    required this.mustChangePin,
  });
}
