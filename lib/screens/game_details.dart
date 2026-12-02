import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:catalogo_games_free/utils/app_utils.dart';
import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';

class GameDetails extends StatefulWidget {
  final GameModel gameModel;

  const GameDetails({super.key, required this.gameModel});

  @override
  State<GameDetails> createState() => _GameDetailsState();
}

class _GameDetailsState extends State<GameDetails> {
  var controller = GameController.game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.gameDetails(widget.gameModel.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: Text(
          widget.gameModel.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Obx(() {
            final favorite = controller.isFavorite(widget.gameModel.id);
            return IconButton(
              tooltip: favorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              icon: Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                color: favorite ? AppColors.danger : null,
              ),
              onPressed: () => controller.toggleFavorite(
                  controller.gameDetail.value?.toGameModel() ?? widget.gameModel),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: const SourceFooter(),
      body: Obx(() {
        final loading = controller.isLoadingDetails.value;
        final error = controller.errorDetails.value;
        final d = controller.gameDetail.value;
        const loadingView =
            LoadingView(message: 'Carregando detalhes do jogo...');

        if (loading || controller.detailsId != widget.gameModel.id) {
          return loadingView;
        }
        if (error != null) {
          return MessageView.error(
            error,
            () => controller.gameDetails(widget.gameModel.id),
          );
        }
        if (d == null) return loadingView;
        return _DetailsContent(d: d);
      }),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  final GameDetailModel d;
  const _DetailsContent({required this.d});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailsHeader(d: d),
                  const SizedBox(height: 20),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _MainColumn(d: d)),
                        const SizedBox(width: 24),
                        SizedBox(width: 360, child: _InfoPanel(d: d)),
                      ],
                    )
                  else ...[
                    _Gallery(d: d),
                    const SizedBox(height: 20),
                    _InfoPanel(d: d),
                    const SizedBox(height: 24),
                    _AboutSection(d: d),
                    const SizedBox(height: 24),
                    _RequirementsSection(d: d),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  final GameDetailModel d;
  const _DetailsHeader({required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          d.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        if (d.developer.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            d.developer,
            style: const TextStyle(color: AppColors.accent, fontSize: 15),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TagChip(text: d.genre, icon: Icons.category),
            TagChip(text: d.platform,
              icon: platformIcon(d.platform),
              color: AppColors.textSecondary,
            ),
            if (d.status.isNotEmpty)
              TagChip(text: d.status,
                icon: Icons.circle,
                color: AppColors.play,
              ),
          ],
        ),
      ],
    );
  }
}

class _MainColumn extends StatelessWidget {
  final GameDetailModel d;
  const _MainColumn({required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Gallery(d: d),
        const SizedBox(height: 28),
        _AboutSection(d: d),
        const SizedBox(height: 28),
        _RequirementsSection(d: d),
      ],
    );
  }
}

class _Gallery extends StatefulWidget {
  final GameDetailModel d;
  const _Gallery({required this.d});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _selected = 0;

  List<String> get _images => widget.d.screenshots.isNotEmpty
      ? widget.d.screenshots
      : [widget.d.thumbnail];

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final current = images[_selected.clamp(0, images.length - 1).toInt()];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: GameImage(image: current, iconSize: 64),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                },
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                itemBuilder: (context, i) {
                  final ativo = i == _selected;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 124,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: ativo
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Opacity(
                            opacity: ativo ? 1 : 0.6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: GameImage(image: images[i], iconSize: 20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Container(height: 2, width: 40, color: AppColors.accent),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  final GameDetailModel d;
  const _AboutSection({required this.d});

  @override
  Widget build(BuildContext context) {
    final text = d.description.isNotEmpty
        ? d.description
        : (d.shortDescription.isNotEmpty
            ? d.shortDescription
            : 'Descrição não informada pela API.');
    return _Section(
      title: 'Sobre o jogo',
      child: SelectableText(
        text,
        style: const TextStyle(
          color: Color(0xFFC6D0DC),
          fontSize: 15,
          height: 1.6,
        ),
      ),
    );
  }
}

class _RequirementsSection extends StatelessWidget {
  final GameDetailModel d;
  const _RequirementsSection({required this.d});

  @override
  Widget build(BuildContext context) {
    final req = d.requirements;
    return _Section(
      title: 'Requisitos mínimos do sistema',
      child: (req == null || req.isEmpty)
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.public, color: AppColors.textSecondary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Requisitos não informados. Jogos de navegador '
                      'normalmente não exigem instalação.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          : Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < req.items.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : const Border(
                                top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 150,
                            child: Text(
                              req.items[i].key,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              req.items[i].value,
                              style: const TextStyle(
                                  color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final GameDetailModel d;
  const _InfoPanel({required this.d});

  @override
  Widget build(BuildContext context) {
    var controller = GameController.game;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: GameImage(image: d.thumbnail),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (d.shortDescription.isNotEmpty) ...[
                  Text(
                    d.shortDescription,
                    style: const TextStyle(
                        color: AppColors.textSecondary, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                ],
                _InfoRow(label: 'Gênero', value: d.genre),
                _InfoRow(label: 'Plataforma', value: d.platform),
                _InfoRow(label: 'Desenvolvedora', value: d.developer),
                _InfoRow(label: 'Publicadora', value: d.publisher),
                _InfoRow(
                    label: 'Lançamento', value: formatDate(d.releaseDate)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Gratuito',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TagChip(text: 'FREE TO PLAY', color: AppColors.play),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => openLink(d.gameUrl),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Jogar grátis'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.play,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final favorite = controller.isFavorite(d.id);
                  return OutlinedButton.icon(
                    onPressed: () => favorite
                        ? controller.removeFavorite(d.id)
                        : controller.addFavorite(d.toGameModel()),
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
                      color: favorite ? AppColors.danger : AppColors.textPrimary,
                    ),
                    label: Text(
                      favorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(
                        color: favorite ? AppColors.danger : AppColors.border,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                }),
                if (d.profileUrl.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => openLink(d.profileUrl),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Ver no FreeToGame.com'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Não informado' : value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
