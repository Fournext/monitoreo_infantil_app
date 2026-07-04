import 'guardian.dart';

class AuthSession {
  final String accessToken;
  final String tokenType;
  final Guardian guardian;

  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.guardian,
  });
}
