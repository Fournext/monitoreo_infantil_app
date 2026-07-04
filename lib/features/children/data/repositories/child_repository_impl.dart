import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/child_repository.dart';
import '../models/child_model.dart';

class ChildRepositoryImpl implements ChildRepository {
  final DioClient _dioClient;

  ChildRepositoryImpl(this._dioClient);

  @override
  Future<List<Child>> getLinkedChildren() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myMonitoringSummary);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final List<dynamic> list = data['children'] ?? [];
        final children = list.map((item) => ChildModel.fromJson(item as Map<String, dynamic>)).toList();

        // Guardar en caché local para validación de alertas de FCM
        final prefs = await SharedPreferences.getInstance();
        final childrenJsonList = children.map((c) => jsonEncode(ChildModel.fromEntity(c).toJson())).toList();
        await prefs.setStringList(AppConstants.keyLinkedChildren, childrenJsonList);

        return children;
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener la lista de niños: $e');
    }
  }

  @override
  Future<List<Child>> getChildrenByDaycare(String daycareCode) async {
    try {
      final children = await getLinkedChildren();
      return children.where((c) => c.daycareCode == daycareCode).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Child> addChildByCode(String code, String daycareCode) async {
    throw UnimplementedError('La vinculación manual de niños no está disponible desde la app de tutores.');
  }
}
