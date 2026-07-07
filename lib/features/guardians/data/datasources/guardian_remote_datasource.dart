import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/guardian_model.dart';
import '../../../children/data/models/child_model.dart';
import '../../../daycares/data/models/daycare_model.dart';
import '../../domain/repositories/guardian_repository.dart';

class GuardianRemoteDataSource {
  final DioClient _dioClient;

  GuardianRemoteDataSource(this._dioClient);

  Future<GuardianModel> getMyProfile() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myProfile);
      if (response.statusCode == 200) {
        return GuardianModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw Exception('Error al obtener perfil del tutor.');
    } catch (e) {
      throw Exception('Error de conexión al obtener perfil: $e');
    }
  }

  Future<List<DaycareModel>> getMyDaycares() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myDaycares);
      if (response.statusCode == 200) {
        final List<dynamic> list = response.data;
        return list.map((item) => DaycareModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener guarderías: $e');
    }
  }

  Future<List<ChildModel>> getMyChildren() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myChildren);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final List<dynamic> list = data['children'] ?? [];
        return list.map((item) => ChildModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener niños vinculados: $e');
    }
  }

  Future<MonitoringSummary> getMyMonitoringSummary() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myMonitoringSummary);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final List<dynamic> childrenList = data['children'] ?? [];
        final children = childrenList.map((item) => ChildModel.fromJson(item as Map<String, dynamic>)).toList();

        // Guardar la lista de niños vinculados en el caché de SharedPreferences para validación de FCM
        try {
          final prefs = await SharedPreferences.getInstance();
          final childrenJsonList = children.map((c) => jsonEncode(c.toJson())).toList();
          await prefs.setStringList(AppConstants.keyLinkedChildren, childrenJsonList);
        } catch (_) {
          // Ignorar fallas al guardar en caché para no romper la carga principal
        }

        return MonitoringSummary(
          totalChildren: data['total_children'] ?? 0,
          totalDaycares: data['total_daycares'] ?? 0,
          activeAlerts: data['active_alerts'] ?? 0,
          children: children,
        );
      }
      throw Exception('Error al obtener el resumen de monitoreo.');
    } catch (e) {
      throw Exception('Error de conexión al obtener resumen: $e');
    }
  }
}
