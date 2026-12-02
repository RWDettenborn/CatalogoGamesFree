import 'dart:convert';

import 'package:get/get.dart';

import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';

/// Toda a comunicação com a API FreeToGame fica aqui (GetConnect).
/// Documentação: https://www.freetogame.com/api-doc
class GameService extends GetConnect {
  static const String baseApi = 'https://www.freetogame.com/api';

  GameService() {
    httpClient.baseUrl = baseApi;
    httpClient.timeout = const Duration(seconds: 20);
  }

  /// GET genérico.
  /// contentType 'text/plain' deixa a requisição "simples" para o navegador,
  /// evitando o preflight de CORS que a API não responde (Flutter Web).
  Future<dynamic> _getJson(String path, {Map<String, String>? query}) async {
    late final Response<dynamic> response;
    try {
      response = await get(
        path,
        query: (query == null || query.isEmpty) ? null : query,
        contentType: 'text/plain',
      );
    } catch (_) {
      throw Exception('Falha de conexão com a API. Verifique sua internet.');
    }

    final code = response.statusCode;
    if (response.status.connectionError || code == null) {
      throw Exception(
          'Sem conexão com a API. Verifique sua internet e tente novamente.');
    }
    if (code == 404) return null; // nada encontrado
    if (code == 429) {
      throw Exception('Muitas requisições. Aguarde alguns segundos.');
    }
    if (response.status.hasError) {
      throw Exception('A API respondeu com erro (HTTP $code). Tente novamente.');
    }

    dynamic body = response.body;
    if (body is String) {
      if (body.trim().isEmpty) return null;
      try {
        body = jsonDecode(body);
      } on FormatException {
        throw Exception('Resposta inválida recebida da API.');
      }
    }
    return body;
  }

  /// GET /games  (+ ?platform=  ?category=  ?sort-by=)
  /// Um único método trata listagem, filtros e ordenação.
  Future<List<GameModel>> fetchGames({
    String? platform,
    String? category,
    String? sortBy,
  }) async {
    final query = <String, String>{};
    if (platform != null && platform.isNotEmpty && platform != 'all') {
      query['platform'] = platform;
    }
    if (category != null && category.isNotEmpty) query['category'] = category;
    if (sortBy != null && sortBy.isNotEmpty) query['sort-by'] = sortBy;

    final body = await _getJson('/games', query: query);

    // Sem resultados a API pode devolver um objeto em vez de lista
    if (body is! List) return <GameModel>[];

    return body
        .whereType<Map>()
        .map((item) => GameModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// GET /game?id=ID
  Future<GameDetailModel> fetchGameById(int id) async {
    final body = await _getJson('/game', query: {'id': '$id'});

    if (body is! Map) {
      throw Exception('Jogo não encontrado.');
    }
    final map = Map<String, dynamic>.from(body);
    if (map['id'] == null) {
      throw Exception(
          map['status_message']?.toString() ?? 'Jogo não encontrado.');
    }
    return GameDetailModel.fromJson(map);
  }
}
