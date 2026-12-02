import 'package:catalogo_games_free/models/game_model.dart';

/// Jogo completo retornado por: GET /game?id=ID
class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String status;
  final String shortDescription;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String profileUrl;
  final SystemRequirements? requirements;
  final List<String> screenshots;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.profileUrl,
    required this.requirements,
    required this.screenshots,
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    // Campos opcionais: podem não existir (ex.: jogos de navegador)
    final req = json['minimum_system_requirements'];
    final shots = json['screenshots'];

    return GameDetailModel(
      id: GameModel.toInt(json['id']),
      title: GameModel.toStr(json['title']),
      thumbnail: GameModel.toStr(json['thumbnail']),
      status: GameModel.toStr(json['status']),
      shortDescription: GameModel.toStr(json['short_description']),
      description: GameModel.toStr(json['description'])
          .replaceAll('\r\n', '\n')
          .replaceAll('\r', '\n'),
      gameUrl: GameModel.toStr(json['game_url']),
      genre: GameModel.toStr(json['genre']),
      platform: GameModel.toStr(json['platform']),
      publisher: GameModel.toStr(json['publisher']),
      developer: GameModel.toStr(json['developer']),
      releaseDate: GameModel.toStr(json['release_date']),
      profileUrl: GameModel.toStr(json['freetogame_profile_url']),
      requirements: req is Map
          ? SystemRequirements.fromJson(Map<String, dynamic>.from(req))
          : null,
      screenshots: shots is List
          ? shots
              .whereType<Map>()
              .map((s) => GameModel.toStr(s['image']))
              .where((url) => url.isNotEmpty)
              .toList()
          : <String>[],
    );
  }

  /// Converte para o modelo resumido (usado na lista de favoritos).
  GameModel toGameModel() => GameModel(
        id: id,
        title: title,
        thumbnail: thumbnail,
        shortDescription: shortDescription,
        gameUrl: gameUrl,
        genre: genre,
        platform: platform,
        publisher: publisher,
        developer: developer,
        releaseDate: releaseDate,
        profileUrl: profileUrl,
      );
}

class SystemRequirements {
  final String os;
  final String processor;
  final String memory;
  final String graphics;
  final String storage;

  SystemRequirements({
    required this.os,
    required this.processor,
    required this.memory,
    required this.graphics,
    required this.storage,
  });

  factory SystemRequirements.fromJson(Map<String, dynamic> json) {
    return SystemRequirements(
      os: GameModel.toStr(json['os']),
      processor: GameModel.toStr(json['processor']),
      memory: GameModel.toStr(json['memory']),
      graphics: GameModel.toStr(json['graphics']),
      storage: GameModel.toStr(json['storage']),
    );
  }

  /// Pares (rótulo, valor) apenas com os campos preenchidos.
  List<MapEntry<String, String>> get itens => [
        MapEntry('Sistema operacional', os),
        MapEntry('Processador', processor),
        MapEntry('Memória', memory),
        MapEntry('Placa de vídeo', graphics),
        MapEntry('Armazenamento', storage),
      ].where((e) => e.value.isNotEmpty && e.value != '?').toList();

  bool get isEmpty => itens.isEmpty;
}
