import 'package:flutter/material.dart';

import 'package:catalogo_games_free/core/app_theme.dart';

/// Imagem da internet com placeholder e tratamento de erro.
/// webHtmlElementStrategy.prefer usa a tag <img> do navegador,
/// evitando o bloqueio de CORS das imagens no Flutter Web.
class GameImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double iconSize;

  const GameImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fica atrás da imagem: aparece enquanto carrega ou se falhar
        Container(
          color: AppColors.card,
          alignment: Alignment.center,
          child: Icon(
            Icons.sports_esports_outlined,
            size: iconSize,
            color: AppColors.textSecondary.withValues(alpha: 0.4),
          ),
        ),
        if (url.isNotEmpty)
          Image.network(
            url,
            fit: fit,
            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
      ],
    );
  }
}
