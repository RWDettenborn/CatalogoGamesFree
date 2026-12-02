import 'package:flutter/material.dart';

import 'package:catalogo_games_free/components/game_card.dart';
import 'package:catalogo_games_free/models/game_model.dart';

/// Grade responsiva de GameCards (GridView.builder).
/// A quantidade de colunas se ajusta à largura da tela.
class GameGrid extends StatelessWidget {
  final List<GameModel> jogos;
  final void Function(GameModel jogo) onTapJogo;
  final bool mostrarRemover;

  /// true na tela inicial: usa o controller de rolagem do NestedScrollView.
  final bool? primary;

  const GameGrid({
    super.key,
    required this.jogos,
    required this.onTapJogo,
    this.mostrarRemover = false,
    this.primary,
  });

  static const double _padding = 16;
  static const double _espaco = 16;
  static const double _larguraMinima = 240;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largura = constraints.maxWidth;
        final colunas = ((largura - _padding * 2 + _espaco) /
                (_larguraMinima + _espaco))
            .floor()
            .clamp(1, 6)
            .toInt();
        final larguraCard =
            (largura - _padding * 2 - _espaco * (colunas - 1)) / colunas;
        final alturaCard = larguraCard * 9 / 16 + 92;

        return GridView.builder(
          primary: primary,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(_padding, 8, _padding, 32),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: colunas,
            mainAxisSpacing: _espaco,
            crossAxisSpacing: _espaco,
            mainAxisExtent: alturaCard,
          ),
          itemCount: jogos.length,
          itemBuilder: (context, index) {
            final jogo = jogos[index];
            return GameCard(
              key: ValueKey(jogo.id),
              jogo: jogo,
              mostrarRemover: mostrarRemover,
              onTap: () => onTapJogo(jogo),
            );
          },
        );
      },
    );
  }
}
