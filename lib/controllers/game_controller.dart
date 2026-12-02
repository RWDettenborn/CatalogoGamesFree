import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/services/game_service.dart';
import 'package:catalogo_games_free/utils/app_utils.dart';

const Map<String, String> platformOptions = {
  'all': 'Todas',
  'windows': 'Windows',
  'browser': 'Navegador',
};

const Map<String?, String> categoryOptions = {
  null: 'Todas',
  'shooter': 'Shooter',
  'mmorpg': 'MMORPG',
  'strategy': 'Strategy',
  'racing': 'Racing',
};

const Map<String?, String> sortOptions = {
  null: 'Padrão',
  'popularity': 'Popularidade',
  'alphabetical': 'Alfabética',
  'release-date': 'Lançamento',
};

class GameController extends GetxController {
  GameService gameService = GameService();
  final GetStorage storage = GetStorage();

  static const String favoritesKey = 'favoritos';
  static const int pageSize = 24;

  var isLoading = false.obs;
  final errorMessage = RxnString();
  var listGamesObs = <GameModel>[].obs;

  final TextEditingController searchController = TextEditingController();
  var searchText = ''.obs;

  var platform = 'all'.obs;
  final category = RxnString();
  final sortBy = RxnString();

  var currentPage = 1.obs;

  var isLoadingDetails = false.obs;
  final errorDetails = RxnString();
  final gameDetail = Rxn<GameDetailModel>();
  int? detailsId;

  var favorites = <GameModel>[].obs;

  int _requestId = 0;

  static GameController get game => Get.find();

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<dynamic> listGames() async {
    final requestId = ++_requestId;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      var list = await gameService.fetchListGames(
        platform: platform.value,
        category: category.value,
        sortBy: sortBy.value,
      );
      if (requestId != _requestId) return listGamesObs;
      listGamesObs.value = list.listGames;
      currentPage.value = 1;
    } catch (e) {
      if (requestId != _requestId) return listGamesObs;
      errorMessage.value = _message(e);
      listGamesObs.clear();
    } finally {
      if (requestId == _requestId) isLoading.value = false;
    }
    return listGamesObs;
  }

  void searchGames(String text) {
    searchText.value = text;
    currentPage.value = 1;
  }

  void clearSearch() {
    searchController.clear();
    searchGames('');
  }

  List<GameModel> get filteredGames {
    final term = searchText.value.trim().toLowerCase();
    if (term.isEmpty) return listGamesObs.toList();
    return listGamesObs
        .where((game) => game.title.toLowerCase().contains(term))
        .toList();
  }

  int get totalPages {
    final total = filteredGames.length;
    if (total == 0) return 1;
    return (total / pageSize).ceil();
  }

  int get page => currentPage.value.clamp(1, totalPages).toInt();

  List<GameModel> get pagedGames {
    final list = filteredGames;
    final start = (page - 1) * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length).toInt();
    return list.sublist(start, end);
  }

  int get firstItem => filteredGames.isEmpty ? 0 : (page - 1) * pageSize + 1;

  int get lastItem => firstItem == 0 ? 0 : firstItem + pagedGames.length - 1;

  void goToPage(int newPage) {
    final target = newPage.clamp(1, totalPages).toInt();
    if (target == currentPage.value) return;
    currentPage.value = target;
  }

  bool get hasFilters =>
      platform.value != 'all' || category.value != null || sortBy.value != null;

  void setPlatform(String value) {
    if (platform.value == value) return;
    platform.value = value;
    listGames();
  }

  void setCategory(String? value) {
    if (category.value == value) return;
    category.value = value;
    listGames();
  }

  void setSortBy(String? value) {
    if (sortBy.value == value) return;
    sortBy.value = value;
    listGames();
  }

  void clearFilters() {
    if (!hasFilters) return;
    platform.value = 'all';
    category.value = null;
    sortBy.value = null;
    listGames();
  }

  Future<void> gameDetails(int id) async {
    detailsId = id;
    gameDetail.value = null;
    errorDetails.value = null;
    isLoadingDetails.value = true;
    try {
      var detail = await gameService.fetchGameDetails(id);
      if (detailsId != id) return;
      gameDetail.value = detail;
    } catch (e) {
      if (detailsId != id) return;
      errorDetails.value = _message(e);
    } finally {
      if (detailsId == id) isLoadingDetails.value = false;
    }
  }

  bool isFavorite(int id) => favorites.any((game) => game.id == id);

  void toggleFavorite(GameModel game) {
    if (isFavorite(game.id)) {
      removeFavorite(game.id);
    } else {
      addFavorite(game);
    }
  }

  void addFavorite(GameModel game) {
    if (isFavorite(game.id)) {
      showMessage('Já está nos favoritos', game.title, icon: Icons.info);
      return;
    }
    favorites.add(game);
    _saveFavorites();
    showMessage('Adicionado aos favoritos', game.title, icon: Icons.favorite);
  }

  void removeFavorite(int id) {
    GameModel? removed;
    for (final game in favorites) {
      if (game.id == id) {
        removed = game;
        break;
      }
    }
    if (removed == null) return;
    favorites.removeWhere((game) => game.id == id);
    _saveFavorites();
    showMessage('Removido dos favoritos', removed.title,
        icon: Icons.heart_broken);
  }

  void _saveFavorites() {
    try {
      storage.write(favoritesKey, favorites.map((game) => game.toJson()).toList());
    } catch (_) {}
  }

  void _loadFavorites() {
    try {
      final data = storage.read(favoritesKey);
      if (data is List) {
        favorites.value = data
            .whereType<Map>()
            .map((item) => GameModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
  }
}
