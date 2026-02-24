import 'dart:convert';

/// Body enviado ao POST /api/games.
/// startDate: "yyyy-MM-dd"  |  startHour: "HH:mm"
class CreateGameRequest {
  const CreateGameRequest({
    required this.startDate,
    required this.startHour,
  });

  final String startDate;
  final String startHour;

  Map<String, dynamic> toMap() => {
        'startDate': startDate,
        'startHour': startHour,
      };

  String toJson() => json.encode(toMap());
}
