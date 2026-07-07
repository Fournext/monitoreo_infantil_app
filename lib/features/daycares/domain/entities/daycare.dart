import 'package:latlong2/latlong.dart';

class Daycare {
  final String code;
  final String name;
  final String address;
  final String status;
  final List<LatLng>? area;

  const Daycare({
    required this.code,
    required this.name,
    required this.address,
    required this.status,
    this.area,
  });

  Daycare copyWith({
    String? code,
    String? name,
    String? address,
    String? status,
    List<LatLng>? area,
  }) {
    return Daycare(
      code: code ?? this.code,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
      area: area ?? this.area,
    );
  }
}
