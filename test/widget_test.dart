import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/models/list_games_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GameModel.fromJson converte a listagem', () {
    final game = GameModel.fromJson({
      'id': 540,
      'title': 'Overwatch',
      'thumbnail': 'https://www.freetogame.com/g/540/thumbnail.jpg',
      'genre': 'Shooter',
      'platform': 'PC (Windows)',
      'release_date': '2022-10-04',
    });

    expect(game.id, 540);
    expect(game.title, 'Overwatch');
    expect(game.genre, 'Shooter');
    expect(game.shortDescription, '');
  });

  test('ListGames.fromJson converte a lista da API', () {
    final list = ListGames.fromJson([
      {'id': 1, 'title': 'Jogo A'},
      {'id': 2, 'title': 'Jogo B'},
    ]);

    expect(list.listGames.length, 2);
    expect(list.listGames.last.title, 'Jogo B');
  });

  test('GameDetailModel aceita campos opcionais ausentes', () {
    final detail =
        GameDetailModel.fromJson({'id': 1, 'title': 'Jogo de navegador'});

    expect(detail.requirements, isNull);
    expect(detail.screenshots, isEmpty);
  });
}
