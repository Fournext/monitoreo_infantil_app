import 'dart:convert';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/daycare.dart';
import '../../domain/repositories/daycare_repository.dart';
import '../datasources/daycare_mock_datasource.dart';
import '../models/daycare_model.dart';

class DaycareRepositoryImpl implements DaycareRepository {
  final LocalStorageService _localStorageService;
  final DaycareMockDatasource _mockDatasource;

  DaycareRepositoryImpl(this._localStorageService, this._mockDatasource);

  @override
  Future<List<Daycare>> getLinkedDaycares() async {
    final list = _localStorageService.getStringList(AppConstants.keyLinkedDaycares);
    if (list == null) {
      return [];
    }
    return list.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;
      return DaycareModel.fromJson(json);
    }).toList();
  }

  @override
  Future<Daycare> addDaycareByCode(String code) async {
    final normalizedCode = code.trim().toUpperCase();
    
    // 1. Simular consulta al servidor
    final daycareModel = await _mockDatasource.getDaycareByCode(normalizedCode);
    if (daycareModel == null) {
      throw Exception('El código de guardería "$normalizedCode" no existe en el sistema.');
    }

    // 2. Leer vinculaciones existentes
    final linked = await getLinkedDaycares();
    final exists = linked.any((element) => element.code == normalizedCode);
    if (exists) {
      throw Exception('Esta guardería ya se encuentra vinculada.');
    }

    // 3. Registrar vinculación
    final model = DaycareModel.fromEntity(daycareModel);
    linked.add(model);
    
    final serialized = linked.map((e) {
      final m = DaycareModel.fromEntity(e);
      return jsonEncode(m.toJson());
    }).toList();
    
    await _localStorageService.setStringList(AppConstants.keyLinkedDaycares, serialized);
    return model;
  }

  @override
  Future<Daycare?> getDaycareDetail(String code) async {
    final linked = await getLinkedDaycares();
    try {
      return linked.firstWhere((element) => element.code == code);
    } catch (_) {
      // Si no la tiene vinculada, intentamos buscarla en la base global
      return await _mockDatasource.getDaycareByCode(code);
    }
  }
}
