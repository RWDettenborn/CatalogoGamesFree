import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/core/app_theme.dart';

/// Filtros por plataforma e categoria + ordenação.
/// Cada seleção dispara uma nova requisição GET /games.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = GameController.to;

    return Obx(
      () => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.tune, size: 18, color: AppColors.accent),
                const SizedBox(width: 8),
                const Text(
                  'Filtros e ordenação',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (c.temFiltros)
                  TextButton.icon(
                    onPressed: c.carregando.value ? null : c.limparFiltros,
                    icon: const Icon(Icons.filter_alt_off, size: 18),
                    label: const Text('Limpar filtros'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                _Grupo(
                  titulo: 'Plataforma',
                  opcoes: kPlataformas.entries
                      .map((e) => _Opcao(
                            rotulo: e.value,
                            selecionado: c.plataforma.value == e.key,
                            onTap: () => c.definirPlataforma(e.key),
                          ))
                      .toList(),
                ),
                _Grupo(
                  titulo: 'Categoria',
                  opcoes: kCategorias.entries
                      .map((e) => _Opcao(
                            rotulo: e.value,
                            selecionado: c.categoria.value == e.key,
                            onTap: () => c.definirCategoria(e.key),
                          ))
                      .toList(),
                ),
                _Grupo(
                  titulo: 'Ordenar por',
                  opcoes: kOrdenacoes.entries
                      .map((e) => _Opcao(
                            rotulo: e.value,
                            selecionado: c.ordenacao.value == e.key,
                            onTap: () => c.definirOrdenacao(e.key),
                          ))
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Opcao {
  final String rotulo;
  final bool selecionado;
  final VoidCallback onTap;
  _Opcao({required this.rotulo, required this.selecionado, required this.onTap});
}

class _Grupo extends StatelessWidget {
  final String titulo;
  final List<_Opcao> opcoes;

  const _Grupo({required this.titulo, required this.opcoes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: opcoes
              .map((o) => ChoiceChip(
                    label: Text(o.rotulo),
                    selected: o.selecionado,
                    showCheckmark: false,
                    onSelected: (_) => o.onTap(),
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    side: BorderSide(
                      color: o.selecionado
                          ? AppColors.accent
                          : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: o.selecionado
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontWeight:
                          o.selecionado ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
