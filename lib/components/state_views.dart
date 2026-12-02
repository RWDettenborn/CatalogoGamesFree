import 'package:flutter/material.dart';

import 'package:catalogo_games_free/core/app_theme.dart';

/// Indicador de carregamento.
class LoadingView extends StatelessWidget {
  final String mensagem;
  const LoadingView({super.key, this.mensagem = 'Carregando jogos...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(strokeWidth: 3.5),
          ),
          const SizedBox(height: 16),
          Text(mensagem,
              style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Mensagem genérica (erro ou lista vazia) com botão opcional.
class MessageView extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String mensagem;
  final String? textoBotao;
  final IconData iconeBotao;
  final VoidCallback? onPressed;
  final Color corIcone;

  const MessageView({
    super.key,
    required this.icone,
    required this.titulo,
    required this.mensagem,
    this.textoBotao,
    this.iconeBotao = Icons.refresh,
    this.onPressed,
    this.corIcone = AppColors.textSecondary,
  });

  /// Erro amigável com "Tentar novamente".
  factory MessageView.erro(String mensagem, VoidCallback onRetry) {
    return MessageView(
      icone: Icons.cloud_off_rounded,
      corIcone: AppColors.danger,
      titulo: 'Algo deu errado',
      mensagem: mensagem,
      textoBotao: 'Tentar novamente',
      onPressed: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: corIcone.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, size: 44, color: corIcone),
              ),
              const SizedBox(height: 18),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                mensagem,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, height: 1.4),
              ),
              if (textoBotao != null && onPressed != null) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onPressed,
                  icon: Icon(iconeBotao),
                  label: Text(textoBotao!),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 16),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
