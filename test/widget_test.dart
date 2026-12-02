import 'package:flutter_test/flutter_test.dart';

import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';

void main() {
  test('GameModel.fromJson converte a listagem', () {
    final jogo = GameModel.fromJson({
      'id': 540,
      'title': 'Overwatch',
      'thumbnail': 'https://www.freetogame.com/g/540/thumbnail.jpg',
      'genre': 'Shooter',
      'platform': 'PC (Windows)',
      'release_date': '2022-10-04',
    });

    expect(jogo.id, 540);
    expect(jogo.title, 'Overwatch');
    expect(jogo.genre, 'Shooter');
    expect(jogo.shortDescription, ''); // campo ausente não quebra
  });

  test('GameDetailModel aceita campos opcionais ausentes', () {
    final d = GameDetailModel.fromJson({'id': 1, 'title': 'Jogo de navegador'});

    expect(d.requirements, isNull);
    expect(d.screenshots, isEmpty);
  });
}
