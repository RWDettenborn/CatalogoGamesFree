import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/core/utils.dart';
import 'package:catalogo_games_free/models/game_model.dart';

/// Componente reutilizável: recebe um jogo e mostra suas informações.
class GameCard extends StatefulWidget {
  final GameModel jogo;
  final VoidCallback onTap;

  /// Na tela de favoritos mostra o botão de remover.
  final bool mostrarRemover;

  const GameCard({
    super.key,
    required this.jogo,
    required this.onTap,
    this.mostrarRemover = false,
  });

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final jogo = widget.jogo;
    final c = GameController.to;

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
                        GameImage(url: jogo.thumbnail),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: widget.mostrarRemover
                              ? _BotaoRedondo(
                                  icone: Icons.delete_outline,
                                  cor: AppColors.danger,
                                  tooltip: 'Remover dos favoritos',
                                  onTap: () => c.removerFavorito(jogo.id),
                                )
                              : Obx(() {
                                  final fav = c.isFavorito(jogo.id);
                                  return _BotaoRedondo(
                                    icone: fav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    cor: fav ? AppColors.danger : Colors.white,
                                    tooltip: fav
                                        ? 'Remover dos favoritos'
                                        : 'Adicionar aos favoritos',
                                    onTap: () => c.alternarFavorito(jogo),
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
                            jogo.title,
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
                              Flexible(child: TagChip(texto: jogo.genre)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  jogo.platform,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Icon(
                                iconePlataforma(jogo.platform),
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

class _BotaoRedondo extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String tooltip;
  final VoidCallback onTap;

  const _BotaoRedondo({
    required this.icone,
    required this.cor,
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
            child: Icon(icone, size: 18, color: cor),
          ),
        ),
      ),
    );
  }
}
