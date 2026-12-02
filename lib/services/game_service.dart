import 'dart:convert';

import 'package:get/get.dart';

import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/list_games_model.dart';

class GameService extends GetConnect {
  String url = 'https://www.freetogame.com/api';

  GameService() {
    httpClient.baseUrl = url;
    httpClient.timeout = const Duration(seconds: 20);
  }

  Future<dynamic> _request(String path, Map<String, String> query) async {
    late final Response<dynamic> response;
    try {
      response = await get(
        path,
        query: query.isEmpty ? null : query,
        contentType: 'text/plain',
      );
    } catch (_) {
      throw Exception('Falha de conexão com a API. Verifique sua internet.');
    }

    final statusCode = response.statusCode;
    if (response.status.connectionError || statusCode == null) {
      throw Exception(
          'Sem conexão com a API. Verifique sua internet e tente novamente.');
    }
    if (statusCode == 404) return null;
    if (statusCode == 429) {
      throw Exception('Muitas requisições. Aguarde alguns segundos.');
    }
    if (response.status.hasError) {
      throw Exception(
          'A API respondeu com erro (HTTP $statusCode). Tente novamente.');
    }

    dynamic body = response.body;
    if (body is String) {
      if (body.trim().isEmpty) return null;
      try {
        body = json.decode(body);
      } on FormatException {
        throw Exception('Resposta inválida recebida da API.');
      }
    }
    return body;
  }

  Future<ListGames> fetchListGames({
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

    final body = await _request('/games', query);

    if (body is List) {
      return ListGames.fromJson(body);
    }
    return ListGames([]);
  }

  Future<GameDetailModel> fetchGameDetails(int id) async {
    final body = await _request('/game', {'id': '$id'});

    if (body is! Map) {
      throw Exception('Jogo não encontrado.');
    }
    final retorno = Map<String, dynamic>.from(body);
    if (retorno['id'] == null) {
      throw Exception(
          retorno['status_message']?.toString() ?? 'Jogo não encontrado.');
    }
    return GameDetailModel.fromJson(retorno);
  }
}
