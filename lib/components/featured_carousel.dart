import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:catalogo_games_free/utils/app_utils.dart';
import 'package:catalogo_games_free/models/game_model.dart';

class FeaturedCarousel extends StatefulWidget {
  final List<GameModel> featuredGames;
  final void Function(GameModel game) onOpen;

  const FeaturedCarousel({
    super.key,
    required this.featuredGames,
    required this.onOpen,
  });

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _next());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (!mounted || !_pageController.hasClients) return;
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    final total = widget.featuredGames.length;
    if (total < 2) return;
    _goTo((_currentPage + 1) % total);
  }

  void _previous() {
    final total = widget.featuredGames.length;
    if (total < 2) return;
    _goTo((_currentPage - 1 + total) % total);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.featuredGames.length;
    if (total == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - 32;
        final wide = availableWidth >= 760;
        final carouselHeight = wide ? 340.0 : availableWidth * 9 / 16 + 200;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          height: carouselHeight,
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
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, i) => _FeaturedSlide(
                    game: widget.featuredGames[i],
                    wide: wide,
                    onOpen: () => widget.onOpen(widget.featuredGames[i]),
                  ),
                ),
              ),
              Positioned(
                right: 20,
                bottom: 18,
                child: Row(
                  children: List.generate(total, (i) {
                    final active = i == _currentPage;
                    return GestureDetector(
                      onTap: () => _goTo(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(left: 6),
                        width: active ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.accent
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (wide && total > 1) ...[
                Positioned(
                  left: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _ArrowButton(icon: Icons.chevron_left, onTap: _previous),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _ArrowButton(icon: Icons.chevron_right, onTap: _next),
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

class _FeaturedSlide extends StatelessWidget {
  final GameModel game;
  final bool wide;
  final VoidCallback onOpen;

  const _FeaturedSlide({required this.game, required this.wide, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const TagChip(text: 'EM DESTAQUE',
          icon: Icons.local_fire_department,
          color: AppColors.gold,
        ),
        SizedBox(height: wide ? 12 : 8),
        Text(
          game.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: wide ? 34 : 22,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        SizedBox(height: wide ? 10 : 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            TagChip(text: game.genre),
            TagChip(text: game.platform,
              icon: platformIcon(game.platform),
              color: AppColors.textSecondary,
            ),
          ],
        ),
        if (wide) ...[
          const SizedBox(height: 12),
          Text(
            game.shortDescription,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style:
                const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
        SizedBox(height: wide ? 18 : 12),
        FilledButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Ver detalhes'),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(
                horizontal: wide ? 22 : 18, vertical: wide ? 16 : 12),
          ),
        ),
      ],
    );

    final imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(wide ? 12 : 0),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: GameImage(image: game.thumbnail, iconSize: 56),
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
      child: wide
          ? Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(64, 24, 24, 24),
                    child: texts,
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 28, 64, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: GestureDetector(onTap: onOpen, child: imageWidget),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(onTap: onOpen, child: imageWidget),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: texts,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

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
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
