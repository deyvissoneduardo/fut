/// Contrato para persistência local de dados de autenticação.
abstract interface class AuthStorage {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> saveUserId(String userId);
  Future<String?> getUserId();
  Future<void> clear();
  Future<bool> hasToken();
}
