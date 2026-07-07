import 'package:latlong2/latlong.dart';
import '../../domain/entities/daycare.dart';

class DaycareModel extends Daycare {
  const DaycareModel({
    required super.code,
    required super.name,
    required super.address,
    required super.status,
    super.area,
  });

  factory DaycareModel.fromJson(Map<String, dynamic> json) {
    List<LatLng>? parsedArea;
    if (json['area'] != null && json['area']['coordinates'] != null) {
      try {
        final coordsList = json['area']['coordinates'] as List<dynamic>;
        if (coordsList.isNotEmpty) {
          final outerRing = coordsList.first as List<dynamic>;
          parsedArea = outerRing.map((coord) {
            final point = coord as List<dynamic>;
            final lng = (point[0] as num).toDouble();
            final lat = (point[1] as num).toDouble();
            return LatLng(lat, lng);
          }).toList();
        }
      } catch (_) {}
    }

    return DaycareModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'ACTIVE',
      area: parsedArea,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'address': address,
      'status': status,
      if (area != null)
        'area': {
          'type': 'Polygon',
          'coordinates': [
            area!.map((latLng) => [latLng.longitude, latLng.latitude]).toList()
          ]
        },
    };
  }

  factory DaycareModel.fromEntity(Daycare daycare) {
    return DaycareModel(
      code: daycare.code,
      name: daycare.name,
      address: daycare.address,
      status: daycare.status,
      area: daycare.area,
    );
  }
}
