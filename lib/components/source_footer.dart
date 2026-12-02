import 'package:flutter/material.dart';

import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/core/utils.dart';

/// Identificação da fonte dos dados com link ativo para FreeToGame.com.
class SourceFooter extends StatelessWidget {
  const SourceFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              const Icon(Icons.info_outline,
                  size: 15, color: AppColors.textSecondary),
              const Text(
                'Dados fornecidos por',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              InkWell(
                onTap: () => abrirLink(kFreeToGameUrl),
                child: const Text(
                  'FreeToGame.com',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
