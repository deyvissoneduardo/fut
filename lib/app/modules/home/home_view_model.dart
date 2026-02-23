import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/repositories/all_names_repository.dart';
import '../../domain/repositories/config_repository.dart';
import '../../domain/repositories/divided_lists_repository.dart';
import '../../domain/repositories/history_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(
    this._dividedListsRepo,
    this._allNamesRepo,
    this._historyRepo,
    this._configRepo,
  ) {
    _load();
  }

  final DividedListsRepository _dividedListsRepo;
  final AllNamesRepository _allNamesRepo;
  final HistoryRepository _historyRepo;
  final ConfigRepository _configRepo;

  final List<String> _allNames = [];
  List<String> get allNames => List.unmodifiable(_allNames);

  void clearAllNames() {
    _allNames.clear();
    _saveAllNames();
    notifyListeners();
  }

  final List<List<String>> _dividedLists = [];
  List<List<String>> get dividedLists => List.unmodifiable(
    _dividedLists.map((l) => List<String>.from(l)).toList(),
  );

  final List<List<List<String>>> _history = [];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController jogadorPorTimeController =
      TextEditingController();
  final TextEditingController minutosController = TextEditingController();

  int get jogadoresPorTime => int.tryParse(jogadorPorTimeController.text) ?? 5;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final List<int> items = List<int>.generate(50, (int index) => index);

  int _sort = 0;
  int get sort => _sort;

  String get totalNamesText => 'Total de Nomes: ${_allNames.length}';
  String get addedNamesText => 'Nomes Adicionados: ${_allNames.join(', ')}';

  final int _time1 = 0;
  int get time1 => _time1;

  final int _time2 = 0;
  int get time2 => _time2;

  /// Cores dos cards em tema escuro (tonalidades que contrastam com texto claro).
  static const List<Color> cardColors = [
    Color(0xFF1E3A5F), // blue
    Color(0xFF1B4332), // green
    Color(0xFF5D4E37), // orange/brown
    Color(0xFF3D2C5C), // purple
    Color(0xFF37474F), // blueGrey
    Color(0xFF5D4E1B), // amber
    Color(0xFF5C2D4A), // pink
    Color(0xFF35464A), // blueGrey variant
    Color(0xFF4E342E), // brown
  ];

  Future<void> _load() async {
    final names = await _allNamesRepo.load();
    _allNames
      ..clear()
      ..addAll(names);

    final lists = await _dividedListsRepo.load();
    _dividedLists
      ..clear()
      ..addAll(lists.map((l) => List<String>.from(l)));

    final history = await _historyRepo.load();
    _history
      ..clear()
      ..addAll(history);

    final jogadores = await _configRepo.loadJogadoresPorTime();
    if (jogadores != null && jogadores.isNotEmpty) {
      jogadorPorTimeController.text = jogadores;
    }

    notifyListeners();
  }

  Future<void> _saveLists() async {
    await _dividedListsRepo.save(
      _dividedLists.map((l) => List<String>.from(l)).toList(),
    );
  }

  Future<void> _saveAllNames() async {
    await _allNamesRepo.save(List<String>.from(_allNames));
  }

  Future<void> saveAllNames() async {
    await _saveAllNames();
  }

  Future<void> _saveHistory() async {
    await _historyRepo.save(
      _history.map((h) => h.map((l) => List<String>.from(l)).toList()).toList(),
    );
  }

  Future<void> saveJogadoresPorTime() async {
    final value = jogadorPorTimeController.text.trim();
    if (value.isNotEmpty) {
      await _configRepo.saveJogadoresPorTime(value);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    minutosController.dispose();
    super.dispose();
  }

  void saveCurrentState() {
    _history.add(_dividedLists.map((l) => List<String>.from(l)).toList());
    _saveHistory();
  }

  Future<void> undoLastChange() async {
    if (_history.isEmpty) return;
    _dividedLists
      ..clear()
      ..addAll(_history.removeLast());
    await _saveLists();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> generateRandomNumber() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    final random = Random(DateTime.now().microsecondsSinceEpoch);
    _sort = random.nextInt(1000000);
    _isLoading = false;
    notifyListeners();
  }

  void onReorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    notifyListeners();
  }

  void divideList() {
    _dividedLists.clear();
    final shuffledNames = List<String>.from(_allNames)..shuffle();
    final chunkSize = jogadoresPorTime;
    for (var i = 0; i < shuffledNames.length; i += chunkSize) {
      final end = i + chunkSize > shuffledNames.length
          ? shuffledNames.length
          : i + chunkSize;
      _dividedLists.add(shuffledNames.sublist(i, end));
    }
    _saveLists();
    notifyListeners();
  }

  void moveListToEnd(int index) {
    saveCurrentState();
    if (index >= _dividedLists.length) return;
    final listToMove = List<String>.from(_dividedLists[index]);
    _dividedLists.removeAt(index);
    _dividedLists.add(listToMove);

    for (var i = 0; i < _dividedLists.length - 1; i++) {
      while (_dividedLists[i].length < jogadoresPorTime &&
          listToMove.isNotEmpty) {
        _dividedLists[i].add(listToMove.removeAt(0));
      }
    }
    _saveLists();
    notifyListeners();
  }

  bool areAllListsFull() {
    return _dividedLists.isNotEmpty &&
        _dividedLists.every((list) => list.length == jogadoresPorTime);
  }

  void addNameToList(String name) {
    if (name.isEmpty) return;
    final allFull = _dividedLists.every(
      (list) => list.length == jogadoresPorTime,
    );
    if (!allFull) {
      for (final list in _dividedLists) {
        if (list.length < jogadoresPorTime) {
          list.add(name);
          break;
        }
      }
    } else {
      _dividedLists.add([name]);
    }
    _saveLists();
    notifyListeners();
  }

  void addNameToAllNames(String name) {
    if (name.isEmpty) return;
    _allNames.add(name);
    _saveAllNames();
    notifyListeners();
  }

  void createNewListWithName(String name) {
    _dividedLists.add([name]);
    _saveLists();
    notifyListeners();
  }

  void createNewList() {
    _dividedLists.add([]);
    _saveLists();
    notifyListeners();
  }

  void clearLists() {
    _dividedLists.clear();
    _saveLists();
    notifyListeners();
  }

  void removeItemFromList(int listIndex, int itemIndex) {
    if (listIndex >= _dividedLists.length) return;
    _dividedLists[listIndex].removeAt(itemIndex);
    if (_dividedLists[listIndex].isEmpty) {
      _dividedLists.removeAt(listIndex);
    }
    _saveLists();
    notifyListeners();
  }

  void addNameFromList(int listIndex) {
    saveCurrentState();
    final name = nameController.text.trim();
    if (name.isEmpty) return;
    if (listIndex >= _dividedLists.length) return;
    _dividedLists[listIndex].add(name);
    nameController.clear();
    _saveLists();
    notifyListeners();
  }

  void setSortZero() {
    _sort = 0;
    notifyListeners();
  }
}
