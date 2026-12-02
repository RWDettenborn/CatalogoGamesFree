import 'package:catalogo_games_free/components/game_card.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:flutter/material.dart';

class GameGrid extends StatelessWidget {
  final List<GameModel> games;
  final void Function(GameModel game) onTapGame;
  final bool showRemove;
  final bool? primary;

  const GameGrid({
    super.key,
    required this.games,
    required this.onTapGame,
    this.showRemove = false,
    this.primary,
  });

  static const double _padding = 16;
  static const double _spacing = 16;
  static const double _minCardWidth = 240;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns =
            ((width - _padding * 2 + _spacing) / (_minCardWidth + _spacing))
                .floor()
                .clamp(1, 6)
                .toInt();
        final cardWidth =
            (width - _padding * 2 - _spacing * (columns - 1)) / columns;
        final cardHeight = cardWidth * 9 / 16 + 92;

        return GridView.builder(
          primary: primary,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(_padding, 8, _padding, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
            mainAxisExtent: cardHeight,
          ),
          itemCount: games.length,
          itemBuilder: (BuildContext context, int index) {
            final game = games[index];
            return GameCard(
              key: ValueKey(game.id),
              gameModel: game,
              showRemove: showRemove,
              onTap: () => onTapGame(game),
            );
          },
        );
      },
    );
  }
}
