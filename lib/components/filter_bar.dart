import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    var controller = GameController.game;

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
                if (controller.hasFilters)
                  TextButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.clearFilters,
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
                _FilterGroup(
                  title: 'Plataforma',
                  options: platformOptions.entries
                      .map((item) => _FilterOption(
                            label: item.value,
                            selected: controller.platform.value == item.key,
                            onTap: () => controller.setPlatform(item.key),
                          ))
                      .toList(),
                ),
                _FilterGroup(
                  title: 'Categoria',
                  options: categoryOptions.entries
                      .map((item) => _FilterOption(
                            label: item.value,
                            selected: controller.category.value == item.key,
                            onTap: () => controller.setCategory(item.key),
                          ))
                      .toList(),
                ),
                _FilterGroup(
                  title: 'Ordenar por',
                  options: sortOptions.entries
                      .map((item) => _FilterOption(
                            label: item.value,
                            selected: controller.sortBy.value == item.key,
                            onTap: () => controller.setSortBy(item.key),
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

class _FilterOption {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  _FilterOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
}

class _FilterGroup extends StatelessWidget {
  final String title;
  final List<_FilterOption> options;

  const _FilterGroup({required this.title, required this.options});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title.toUpperCase(),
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
          children: options
              .map((option) => ChoiceChip(
                    label: Text(option.label),
                    selected: option.selected,
                    showCheckmark: false,
                    onSelected: (_) => option.onTap(),
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    side: BorderSide(
                      color: option.selected
                          ? AppColors.accent
                          : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: option.selected
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontWeight: option.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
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
