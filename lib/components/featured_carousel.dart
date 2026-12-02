import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/core/utils.dart';
import 'package:catalogo_games_free/models/game_model.dart';

/// Carrossel de destaques no topo da loja (estilo Epic/Steam).
class FeaturedCarousel extends StatefulWidget {
  final List<GameModel> destaques;
  final void Function(GameModel jogo) onAbrir;

  const FeaturedCarousel({
    super.key,
    required this.destaques,
    required this.onAbrir,
  });

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _proxima());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _irPara(int pagina) {
    if (!mounted || !_pageController.hasClients) return;
    _pageController.animateToPage(
      pagina,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
    );
  }

  void _proxima() {
    final total = widget.destaques.length;
    if (total < 2) return;
    _irPara((_pagina + 1) % total);
  }

  void _anterior() {
    final total = widget.destaques.length;
    if (total < 2) return;
    _irPara((_pagina - 1 + total) % total);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.destaques.length;
    if (total == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final largura = constraints.maxWidth - 32;
        final largo = largura >= 760;
        final altura = largo ? 340.0 : largura * 9 / 16 + 200;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          height: altura,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: total,
                  onPageChanged: (i) => setState(() => _pagina = i),
                  itemBuilder: (context, i) => _Slide(
                    jogo: widget.destaques[i],
                    largo: largo,
                    onAbrir: () => widget.onAbrir(widget.destaques[i]),
                  ),
                ),
              ),
              // Indicadores (bolinhas)
              Positioned(
                right: 20,
                bottom: 18,
                child: Row(
                  children: List.generate(total, (i) {
                    final ativo = i == _pagina;
                    return GestureDetector(
                      onTap: () => _irPara(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(left: 6),
                        width: ativo ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: ativo
                              ? AppColors.accent
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (largo && total > 1) ...[
                Positioned(
                  left: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _Seta(icone: Icons.chevron_left, onTap: _anterior),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _Seta(icone: Icons.chevron_right, onTap: _proxima),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Slide extends StatelessWidget {
  final GameModel jogo;
  final bool largo;
  final VoidCallback onAbrir;

  const _Slide({required this.jogo, required this.largo, required this.onAbrir});

  @override
  Widget build(BuildContext context) {
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const TagChip(
          texto: 'EM DESTAQUE',
          icone: Icons.local_fire_department,
          cor: AppColors.gold,
        ),
        SizedBox(height: largo ? 12 : 8),
        Text(
          jogo.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: largo ? 34 : 22,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        SizedBox(height: largo ? 10 : 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            TagChip(texto: jogo.genre),
            TagChip(
              texto: jogo.platform,
              icone: iconePlataforma(jogo.platform),
              cor: AppColors.textSecondary,
            ),
          ],
        ),
        if (largo) ...[
          const SizedBox(height: 12),
          Text(
            jogo.shortDescription,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style:
                const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
        SizedBox(height: largo ? 18 : 12),
        FilledButton.icon(
          onPressed: onAbrir,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Ver detalhes'),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(
                horizontal: largo ? 22 : 18, vertical: largo ? 16 : 12),
          ),
        ),
      ],
    );

    final imagem = ClipRRect(
      borderRadius: BorderRadius.circular(largo ? 12 : 0),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: GameImage(url: jogo.thumbnail, iconSize: 56),
      ),
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14273F), AppColors.surface, Color(0xFF0E1218)],
        ),
      ),
      child: largo
          ? Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(64, 24, 24, 24),
                    child: textos,
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 28, 64, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: GestureDetector(onTap: onAbrir, child: imagem),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(onTap: onAbrir, child: imagem),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: textos,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Seta extends StatelessWidget {
  final IconData icone;
  final VoidCallback onTap;

  const _Seta({required this.icone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icone, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
