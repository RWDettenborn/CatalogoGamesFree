import 'package:catalogo_games_free/utils/app_theme.dart';
import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int firstItem;
  final int lastItem;
  final int totalItems;
  final ValueChanged<int> onPageChanged;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.firstItem,
    required this.lastItem,
    required this.totalItems,
    required this.onPageChanged,
  });

  List<int?> _visiblePages() {
    if (totalPages <= 7) {
      return List.generate(totalPages, (index) => index + 1);
    }
    final pages = <int>{1, totalPages};
    for (var p = currentPage - 1; p <= currentPage + 1; p++) {
      if (p > 1 && p < totalPages) pages.add(p);
    }
    if (currentPage <= 3) pages.addAll([2, 3, 4]);
    if (currentPage >= totalPages - 2) {
      pages.addAll([totalPages - 3, totalPages - 2, totalPages - 1]);
    }
    final sorted = pages.toList()..sort();
    final result = <int?>[];
    for (var i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) result.add(null);
      result.add(sorted[i]);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final hasPrevious = currentPage > 1;
    final hasNext = currentPage < totalPages;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;

        final navigation = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact)
              _NavButton(
                icon: Icons.first_page,
                tooltip: 'Primeira página',
                onTap: hasPrevious ? () => onPageChanged(1) : null,
              ),
            _NavButton(
              icon: Icons.chevron_left,
              tooltip: 'Página anterior',
              onTap: hasPrevious ? () => onPageChanged(currentPage - 1) : null,
            ),
            if (compact)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Página $currentPage de $totalPages',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              ..._visiblePages().map(
                (page) => page == null
                    ? const SizedBox(
                        width: 28,
                        child: Center(
                          child: Icon(Icons.more_horiz,
                              size: 18, color: AppColors.textSecondary),
                        ),
                      )
                    : _PageButton(
                        page: page,
                        selected: page == currentPage,
                        onTap: () => onPageChanged(page),
                      ),
              ),
            _NavButton(
              icon: Icons.chevron_right,
              tooltip: 'Próxima página',
              onTap: hasNext ? () => onPageChanged(currentPage + 1) : null,
            ),
            if (!compact)
              _NavButton(
                icon: Icons.last_page,
                tooltip: 'Última página',
                onTap: hasNext ? () => onPageChanged(totalPages) : null,
              ),
          ],
        );

        final info = Text(
          'Mostrando $firstItem-$lastItem de $totalItems jogos',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        );

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: compact
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [navigation, info],
                )
              : Row(
                  children: [
                    Expanded(child: info),
                    navigation,
                    const Expanded(child: SizedBox()),
                  ],
                ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _NavButton({required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon),
      color: AppColors.textPrimary,
      disabledColor: AppColors.textSecondary.withValues(alpha: 0.35),
    );
  }
}

class _PageButton extends StatelessWidget {
  final int page;
  final bool selected;
  final VoidCallback onTap;

  const _PageButton({
    required this.page,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? AppColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: selected ? null : onTap,
          child: SizedBox(
            width: 38,
            height: 36,
            child: Center(
              child: Text(
                '$page',
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
