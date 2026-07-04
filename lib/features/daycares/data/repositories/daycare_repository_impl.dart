import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/daycare.dart';
import '../../domain/repositories/daycare_repository.dart';
import '../models/daycare_model.dart';

class DaycareRepositoryImpl implements DaycareRepository {
  final DioClient _dioClient;

  DaycareRepositoryImpl(this._dioClient);

  @override
  Future<List<Daycare>> getLinkedDaycares() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myDaycares);
      if (response.statusCode == 200) {
        final List<dynamic> list = response.data;
        return list.map((item) => DaycareModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener las guarderías vinculadas: $e');
    }
  }

  @override
  Future<Daycare?> getDaycareDetail(String code) async {
    try {
      final daycares = await getLinkedDaycares();
      final index = daycares.indexWhere((element) => element.code == code);
      if (index != -1) {
        return daycares[index];
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Daycare> addDaycareByCode(String code) async {
    // Vínculos se manejan por backend admin, no por la app de tutor.
    throw UnimplementedError('La vinculación manual de guarderías no está disponible desde la app de tutores.');
  }
}
