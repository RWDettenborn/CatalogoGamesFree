import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:catalogo_games_free/controller_binding.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/screens/game_list_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await GetStorage.init(); // favoritos salvos (extra)
  } catch (_) {}
  ControllerBinding().dependencies();
  runApp(const GameHubApp());
}

class GameHubApp extends StatelessWidget {
  const GameHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Game Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      defaultTransition: Transition.fadeIn,
      home: const GameListPage(),
    );
  }
}
