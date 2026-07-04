import '../repositories/auth_repository.dart';

class ChangePinUseCase {
  final AuthRepository _repository;

  ChangePinUseCase(this._repository);

  Future<void> execute({
    required String currentPin,
    required String newPin,
    required String confirmPin,
  }) async {
    if (currentPin.isEmpty || newPin.isEmpty || confirmPin.isEmpty) {
      throw Exception('Todos los campos son obligatorios.');
    }
    if (newPin != confirmPin) {
      throw Exception('El nuevo PIN y su confirmación no coinciden.');
    }
    if (newPin == currentPin) {
      throw Exception('El nuevo PIN no puede ser igual al PIN actual.');
    }
    if (newPin.length != 4 && newPin.length != 6) {
      throw Exception('El nuevo PIN debe tener exactamente 4 o 6 dígitos.');
    }
    final isDigits = RegExp(r'^\d+$').hasMatch(newPin);
    if (!isDigits) {
      throw Exception('El nuevo PIN debe contener únicamente dígitos numéricos.');
    }

    await _repository.changePin(currentPin, newPin);
  }
}
