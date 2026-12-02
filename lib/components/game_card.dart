import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:catalogo_games_free/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GameCard extends StatefulWidget {
  final GameModel gameModel;
  final VoidCallback onTap;
  final bool showRemove;

  const GameCard({
    super.key,
    required this.gameModel,
    required this.onTap,
    this.showRemove = false,
  });

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  var controller = GameController.game;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.gameModel;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 160),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _hover ? AppColors.cardHover : AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hover
                  ? AppColors.accent.withValues(alpha: 0.6)
                  : AppColors.border,
            ),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.22),
                      blurRadius: 18,
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GameImage(image: game.thumbnail),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: widget.showRemove
                              ? _RoundButton(
                                  icon: Icons.delete_outline,
                                  color: AppColors.danger,
                                  tooltip: 'Remover dos favoritos',
                                  onTap: () =>
                                      controller.removeFavorite(game.id),
                                )
                              : Obx(() {
                                  final favorite =
                                      controller.isFavorite(game.id);
                                  return _RoundButton(
                                    icon: favorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: favorite
                                        ? AppColors.danger
                                        : Colors.white,
                                    tooltip: favorite
                                        ? 'Remover dos favoritos'
                                        : 'Adicionar aos favoritos',
                                    onTap: () => controller.toggleFavorite(game),
                                  );
                                }),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            game.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Row(
                            children: [
                              Flexible(child: TagChip(text: game.genre)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  game.platform,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Icon(
                                platformIcon(game.platform),
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.55),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}
