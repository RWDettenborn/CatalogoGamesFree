import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/components/game_grid.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/screens/game_detail_page.dart';

/// Lista pessoal de favoritos (RxList + Obx).
class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = GameController.to;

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
              if (c.favoritos.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${c.favoritos.length}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SourceFooter(),
      body: Obx(() {
        if (c.favoritos.isEmpty) {
          return MessageView(
            icone: Icons.favorite_border,
            corIcone: AppColors.danger,
            titulo: 'Nenhum favorito ainda',
            mensagem:
                'Abra um jogo e toque em "Adicionar aos favoritos" para montar sua lista.',
            textoBotao: 'Explorar jogos',
            iconeBotao: Icons.storefront,
            onPressed: () => Get.back(),
          );
        }
        return GameGrid(
          jogos: c.favoritos.toList(),
          mostrarRemover: true,
          onTapJogo: (jogo) => Get.to(() => GameDetailPage(jogo: jogo)),
        );
      }),
    );
  }
}
