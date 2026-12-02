import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:flutter/material.dart';

class GameImage extends StatelessWidget {
  final String image;
  final BoxFit fit;
  final double iconSize;

  const GameImage({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: AppColors.card,
          alignment: Alignment.center,
          child: Icon(
            Icons.sports_esports_outlined,
            size: iconSize,
            color: AppColors.textSecondary.withValues(alpha: 0.4),
          ),
        ),
        if (image.isNotEmpty)
          Image.network(
            image,
            fit: fit,
            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}
