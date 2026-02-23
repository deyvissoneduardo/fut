abstract class AllNamesRepository {
  Future<List<String>> load();
  Future<void> save(List<String> names);
}
