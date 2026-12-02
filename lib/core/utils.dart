import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:catalogo_games_free/core/app_theme.dart';

const String kFreeToGameUrl = 'https://www.freetogame.com';

/// Converte "2022-10-04" em "04/10/2022".
String formatarData(String data) {
  final d = DateTime.tryParse(data);
  if (d == null) return data.isEmpty ? 'Não informado' : data;
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year}';
}

/// Ícone conforme a plataforma retornada pela API.
IconData iconePlataforma(String plataforma) {
  final p = plataforma.toLowerCase();
  final web = p.contains('web') || p.contains('browser');
  final pc = p.contains('windows') || p.contains('pc');
  if (web && pc) return Icons.devices;
  if (web) return Icons.public;
  return Icons.desktop_windows;
}

/// Feedback padrão com Get.snackbar.
void mostrarAviso(String titulo, String mensagem,
    {bool erro = false, IconData? icone}) {
  if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
  Get.snackbar(
    titulo,
    mensagem,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor:
        (erro ? AppColors.danger : AppColors.cardHover).withValues(alpha: 0.97),
    colorText: Colors.white,
    icon: Icon(icone ?? (erro ? Icons.error_outline : Icons.check_circle),
        color: Colors.white),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    maxWidth: 480,
    duration: const Duration(seconds: 2),
  );
}

/// Abre um link externo (nova aba no navegador).
Future<void> abrirLink(String url) async {
  final uri = Uri.tryParse(url);
  if (url.isEmpty || uri == null) {
    mostrarAviso('Link indisponível', 'Este jogo não possui link.', erro: true);
    return;
  }
  try {
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!ok) throw Exception();
  } catch (_) {
    mostrarAviso('Erro', 'Não foi possível abrir o link.', erro: true);
  }
}
