import '../../domain/entities/auth_session.dart';
import 'guardian_model.dart';

class TokenResponseModel extends AuthSession {
  const TokenResponseModel({
    required super.accessToken,
    required super.tokenType,
    required super.guardian,
  });

  factory TokenResponseModel.fromJson(Map<String, dynamic> json) {
    return TokenResponseModel(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? 'bearer',
      guardian: json['guardian'] != null
          ? GuardianModel.fromJson(json['guardian'] as Map<String, dynamic>)
          : const GuardianModel(
              id: '',
              code: '',
              fullName: '',
              status: 'INACTIVE',
              mustChangePin: false,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'guardian': (guardian as GuardianModel).toJson(),
    };
  }
}
