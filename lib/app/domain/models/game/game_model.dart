import 'dart:convert';

class GameModel {
  const GameModel({
    required this.id,
    required this.gameDate,
    required this.released,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final DateTime gameDate;
  final bool released;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory GameModel.fromMap(Map<String, dynamic> map) {
    return GameModel(
      id: map['id'] as String,
      gameDate: DateTime.parse(map['gameDate'] as String),
      released: map['released'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  factory GameModel.fromJson(String source) =>
      GameModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
