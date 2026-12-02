import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:catalogo_games_free/utils/app_theme.dart';

const String freeToGameUrl = 'https://www.freetogame.com';

String formatDate(String date) {
  final parsed = DateTime.tryParse(date);
  if (parsed == null) return date.isEmpty ? 'Não informado' : date;
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  return '${twoDigits(parsed.day)}/${twoDigits(parsed.month)}/${parsed.year}';
}

IconData platformIcon(String platform) {
  final p = platform.toLowerCase();
  final web = p.contains('web') || p.contains('browser');
  final pc = p.contains('windows') || p.contains('pc');
  if (web && pc) return Icons.devices;
  if (web) return Icons.public;
  return Icons.desktop_windows;
}

void showMessage(String title, String message,
    {bool isError = false, IconData? icon}) {
  if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: (isError ? AppColors.danger : AppColors.cardHover)
        .withValues(alpha: 0.97),
    colorText: Colors.white,
    icon: Icon(icon ?? (isError ? Icons.error_outline : Icons.check_circle),
        color: Colors.white),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    maxWidth: 480,
    duration: const Duration(seconds: 2),
  );
}

Future<void> openLink(String url) async {
  final uri = Uri.tryParse(url);
  if (url.isEmpty || uri == null) {
    showMessage('Link indisponível', 'Este jogo não possui link.',
        isError: true);
    return;
  }
  try {
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!opened) throw Exception();
  } catch (_) {
    showMessage('Erro', 'Não foi possível abrir o link.', isError: true);
  }
}
