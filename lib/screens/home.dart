import 'package:catalogo_games_free/components/featured_carousel.dart';
import 'package:catalogo_games_free/components/filter_bar.dart';
import 'package:catalogo_games_free/components/game_grid.dart';
import 'package:catalogo_games_free/components/pagination_bar.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/screens/favorites.dart';
import 'package:catalogo_games_free/screens/game_details.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.title});

  final String title;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var controller = GameController.game;

  final GlobalKey<NestedScrollViewState> _scrollKey =
      GlobalKey<NestedScrollViewState>();

  @override
  void initState() {
    super.initState();
    controller.listGames();
  }

  void _openDetails(GameModel game) {
    Get.to(() => GameDetails(gameModel: game));
  }

  void _changePage(int page) {
    controller.goToPage(page);
    final innerController = _scrollKey.currentState?.innerController;
    if (innerController != null && innerController.hasClients) {
      innerController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            const _Logo(),
            if (!compact) ...[
              const SizedBox(width: 12),
              Text(
                widget.title.toUpperCase(),
                style: const TextStyle(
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
                  child: const _SearchField(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.listGames(),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Meus favoritos',
              onPressed: () => Get.to(() => const Favorites()),
              icon: Badge(
                isLabelVisible: controller.favorites.isNotEmpty,
                label: Text('${controller.favorites.length}'),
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
        key: _scrollKey,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Obx(() {
              final showFeatured = controller.searchText.value.trim().isEmpty &&
                  !controller.isLoading.value &&
                  controller.errorMessage.value == null &&
                  controller.listGamesObs.isNotEmpty;
              if (!showFeatured) return const SizedBox.shrink();
              final featuredGames = controller.listGamesObs.take(5).toList();
              return FeaturedCarousel(
                key: ValueKey(featuredGames.map((game) => game.id).join('-')),
                featuredGames: featuredGames,
                onOpen: _openDetails,
              );
            }),
          ),
          const SliverToBoxAdapter(child: FilterBar()),
          const SliverToBoxAdapter(child: _SectionHeader()),
        ],
        body: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView();
          }
          if (controller.errorMessage.value != null) {
            return MessageView.error(
              controller.errorMessage.value!,
              controller.listGames,
            );
          }

          final filteredGames = controller.filteredGames;

          if (filteredGames.isEmpty) {
            final term = controller.searchText.value.trim();
            if (term.isNotEmpty) {
              return MessageView(
                icon: Icons.search_off,
                title: 'Nenhum jogo encontrado',
                message: 'Não há jogos com "$term" no nome.',
                buttonText: 'Limpar busca',
                buttonIcon: Icons.clear,
                onPressed: controller.clearSearch,
              );
            }
            if (controller.hasFilters) {
              return MessageView(
                icon: Icons.filter_alt_off,
                title: 'Nenhum resultado',
                message: 'Nenhum jogo corresponde aos filtros escolhidos.',
                buttonText: 'Limpar filtros',
                buttonIcon: Icons.filter_alt_off,
                onPressed: controller.clearFilters,
              );
            }
            return MessageView(
              icon: Icons.videogame_asset_off,
              title: 'Lista vazia',
              message: 'A API não retornou jogos no momento.',
              buttonText: 'Atualizar',
              onPressed: controller.listGames,
            );
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.listGames,
                  child: GameGrid(
                    games: controller.pagedGames,
                    onTapGame: _openDetails,
                    primary: true,
                  ),
                ),
              ),
              if (controller.totalPages > 1)
                PaginationBar(
                  currentPage: controller.page,
                  totalPages: controller.totalPages,
                  firstItem: controller.firstItem,
                  lastItem: controller.lastItem,
                  totalItems: filteredGames.length,
                  onPageChanged: _changePage,
                ),
            ],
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

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    var controller = GameController.game;

    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.searchGames,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Buscar jogos pelo nome',
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
          suffixIcon: Obx(
            () => controller.searchText.value.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: controller.clearSearch,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    var controller = GameController.game;

    return Obx(() {
      final term = controller.searchText.value.trim();
      final total = controller.filteredGames.length;
      final title =
          term.isEmpty ? 'Jogos gratuitos' : 'Resultados para "$term"';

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
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!controller.isLoading.value &&
                controller.errorMessage.value == null)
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
