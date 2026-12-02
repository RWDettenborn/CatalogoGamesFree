import 'package:catalogo_games_free/models/game_model.dart';

class ListGames {
  final List<GameModel> listGames;

  ListGames(this.listGames);

  ListGames.fromJson(List<dynamic> json)
      : listGames = json
            .whereType<Map>()
            .map((item) => GameModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
}
