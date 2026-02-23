abstract class HistoryRepository {
  Future<List<List<List<String>>>> load();
  Future<void> save(List<List<List<String>>> history);
}
