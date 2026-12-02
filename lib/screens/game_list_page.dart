import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/components/featured_carousel.dart';
import 'package:catalogo_games_free/components/filter_bar.dart';
import 'package:catalogo_games_free/components/game_grid.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/screens/favorite_page.dart';
import 'package:catalogo_games_free/screens/game_detail_page.dart';

/// Tela inicial: GET /games, busca, filtros, destaques e grade de jogos.
class GameListPage extends StatelessWidget {
  const GameListPage({super.key});

  void _abrirDetalhes(GameModel jogo) {
    Get.to(() => GameDetailPage(jogo: jogo));
  }

  @override
  Widget build(BuildContext context) {
    final c = GameController.to;
    final larguraTela = MediaQuery.sizeOf(context).width;
    final compacto = larguraTela < 640;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            const _Logo(),
            if (!compacto) ...[
              const SizedBox(width: 12),
              const Text(
                'GAME HUB',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 28),
            ] else
              const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: const _CampoBusca(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            icon: const Icon(Icons.refresh),
            onPressed: () => c.carregarJogos(),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Meus favoritos',
              onPressed: () => Get.to(() => const FavoritePage()),
              icon: Badge(
                isLabelVisible: c.favoritos.isNotEmpty,
                label: Text('${c.favoritos.length}'),
                backgroundColor: AppColors.danger,
                child: const Icon(Icons.favorite_outline),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: const SourceFooter(),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // Destaques (some durante a busca)
          SliverToBoxAdapter(
            child: Obx(() {
              final mostrar = c.busca.value.trim().isEmpty &&
                  !c.carregando.value &&
                  c.erro.value == null &&
                  c.jogos.isNotEmpty;
              if (!mostrar) return const SizedBox.shrink();
              final destaques = c.jogos.take(5).toList();
              return FeaturedCarousel(
                key: ValueKey(destaques.map((j) => j.id).join('-')),
                destaques: destaques,
                onAbrir: _abrirDetalhes,
              );
            }),
          ),
          const SliverToBoxAdapter(child: FilterBar()),
          SliverToBoxAdapter(child: _CabecalhoSecao(controller: c)),
        ],
        body: Obx(() {
          if (c.carregando.value) {
            return const LoadingView();
          }
          if (c.erro.value != null) {
            return MessageView.erro(c.erro.value!, c.carregarJogos);
          }

          final visiveis = c.jogosVisiveis;

          if (visiveis.isEmpty) {
            final termo = c.busca.value.trim();
            if (termo.isNotEmpty) {
              return MessageView(
                icone: Icons.search_off,
                titulo: 'Nenhum jogo encontrado',
                mensagem: 'Não há jogos com "$termo" no nome.',
                textoBotao: 'Limpar busca',
                iconeBotao: Icons.clear,
                onPressed: c.limparBusca,
              );
            }
            if (c.temFiltros) {
              return MessageView(
                icone: Icons.filter_alt_off,
                titulo: 'Nenhum resultado',
                mensagem: 'Nenhum jogo corresponde aos filtros escolhidos.',
                textoBotao: 'Limpar filtros',
                iconeBotao: Icons.filter_alt_off,
                onPressed: c.limparFiltros,
              );
            }
            return MessageView(
              icone: Icons.videogame_asset_off,
              titulo: 'Lista vazia',
              mensagem: 'A API não retornou jogos no momento.',
              textoBotao: 'Atualizar',
              onPressed: c.carregarJogos,
            );
          }

          return RefreshIndicator(
            onRefresh: c.carregarJogos,
            child: GameGrid(
              jogos: visiveis,
              onTapJogo: _abrirDetalhes,
              primary: true,
            ),
          );
        }),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [AppColors.accent, AppColors.accentDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.sports_esports, color: Colors.white, size: 22),
    );
  }
}

class _CampoBusca extends StatelessWidget {
  const _CampoBusca();

  @override
  Widget build(BuildContext context) {
    final c = GameController.to;
    return SizedBox(
      height: 42,
      child: TextField(
        controller: c.buscaController,
        onChanged: c.atualizarBusca,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Buscar jogos pelo nome',
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon:
              const Icon(Icons.search, color: AppColors.textSecondary),
          suffixIcon: Obx(
            () => c.busca.value.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: c.limparBusca,
                  ),
          ),
          filled: true,
          fillColor: AppColors.card,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _CabecalhoSecao extends StatelessWidget {
  final GameController controller;
  const _CabecalhoSecao({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Obx(() {
      final termo = c.busca.value.trim();
      final total = c.jogosVisiveis.length;
      final titulo =
          termo.isEmpty ? 'Jogos gratuitos' : 'Resultados para "$termo"';
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!c.carregando.value && c.erro.value == null)
              Text(
                '$total ${total == 1 ? 'jogo' : 'jogos'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
          ],
        ),
      );
    });
  }
}
