import 'dart:convert';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/child_repository.dart';
import '../datasources/child_mock_datasource.dart';
import '../models/child_model.dart';

class ChildRepositoryImpl implements ChildRepository {
  final LocalStorageService _localStorageService;
  final ChildMockDatasource _mockDatasource;

  ChildRepositoryImpl(this._localStorageService, this._mockDatasource);

  @override
  Future<List<Child>> getLinkedChildren() async {
    final list = _localStorageService.getStringList(AppConstants.keyLinkedChildren);
    if (list == null) {
      return [];
    }
    return list.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;
      return ChildModel.fromJson(json);
    }).toList();
  }

  @override
  Future<Child> addChildByCode(String code, String daycareCode) async {
    final normalizedCode = code.trim().toUpperCase();
    final normalizedDaycareCode = daycareCode.trim().toUpperCase();

    // 1. Validar contra el servidor simulado
    final childModel = await _mockDatasource.getChildByCode(normalizedCode);
    if (childModel == null) {
      throw Exception('El código del niño "$normalizedCode" no existe.');
    }

    // 2. Validar que el niño pertenezca a la guardería seleccionada
    if (childModel.daycareCode != normalizedDaycareCode) {
      throw Exception('El niño no pertenece a la guardería seleccionada.');
    }

    // 3. Cargar la lista existente
    final linked = await getLinkedChildren();
    final exists = linked.any((element) => element.code == normalizedCode);
    if (exists) {
      throw Exception('Este niño ya se encuentra vinculado.');
    }

    // 4. Agregar a vinculados
    final model = ChildModel.fromEntity(childModel);
    linked.add(model);
    
    final serialized = linked.map((e) {
      final m = ChildModel.fromEntity(e);
      return jsonEncode(m.toJson());
    }).toList();
    
    await _localStorageService.setStringList(AppConstants.keyLinkedChildren, serialized);

    // Si es el primer niño vinculado, configurarlo como activo automáticamente
    final activeCode = _localStorageService.getString(AppConstants.keyActiveChildCode);
    if (activeCode == null || activeCode.isEmpty) {
      await setActiveChild(model.code);
    }

    return model;
  }

  @override
  Future<Child?> getActiveChild() async {
    final activeCode = _localStorageService.getString(AppConstants.keyActiveChildCode);
    if (activeCode == null || activeCode.isEmpty) {
      // Si no hay seleccionado, intentamos retornar el primero de la lista
      final list = await getLinkedChildren();
      if (list.isNotEmpty) {
        await setActiveChild(list.first.code);
        return list.first;
      }
      return null;
    }
    
    final linked = await getLinkedChildren();
    try {
      return linked.firstWhere((element) => element.code == activeCode);
    } catch (_) {
      // Si el código activo ya no está en la lista de vinculados
      if (linked.isNotEmpty) {
        await setActiveChild(linked.first.code);
        return linked.first;
      }
      return null;
    }
  }

  @override
  Future<void> setActiveChild(String code) async {
    await _localStorageService.setString(AppConstants.keyActiveChildCode, code.trim().toUpperCase());
  }

  @override
  Future<List<Child>> getChildrenByDaycare(String daycareCode) async {
    final linked = await getLinkedChildren();
    return linked.where((element) => element.daycareCode == daycareCode).toList();
  }
}
