/// Contrato para persistência das listas divididas.
abstract class DividedListsRepository {
  /// Carrega as listas persistidas.
  Future<List<List<String>>> load();

  /// Persiste as listas.
  Future<void> save(List<List<String>> lists);
}
