abstract class ConfigRepository {
  Future<String?> loadJogadoresPorTime();
  Future<void> saveJogadoresPorTime(String value);
}
