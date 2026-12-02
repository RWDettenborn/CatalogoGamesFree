import 'package:catalogo_games_free/components/game_grid.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/screens/game_details.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Favorites extends StatefulWidget {
  const Favorites({super.key});

  @override
  State<Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends State<Favorites> {
  var controller = GameController.game;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Row(
            children: [
              const Icon(Icons.favorite, color: AppColors.danger),
              const SizedBox(width: 10),
              const Text('Meus favoritos'),
              const SizedBox(width: 10),
              if (controller.favorites.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${controller.favorites.length}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SourceFooter(),
      body: Obx(() {
        if (controller.favorites.isEmpty) {
          return MessageView(
            icon: Icons.favorite_border,
            iconColor: AppColors.danger,
            title: 'Nenhum favorito ainda',
            message:
                'Abra um jogo e toque em "Adicionar aos favoritos" para montar sua lista.',
            buttonText: 'Explorar jogos',
            buttonIcon: Icons.storefront,
            onPressed: () => Get.back(),
          );
        }
        return GameGrid(
          games: controller.favorites.toList(),
          showRemove: true,
          onTapGame: (game) => Get.to(() => GameDetails(gameModel: game)),
        );
      }),
    );
  }
}
