import 'package:catalogo_games_free/models/game_model.dart';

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

  GameDetailModel(
    this.id,
    this.title,
    this.thumbnail,
    this.status,
    this.shortDescription,
    this.description,
    this.gameUrl,
    this.genre,
    this.platform,
    this.publisher,
    this.developer,
    this.releaseDate,
    this.profileUrl,
    this.requirements,
    this.screenshots,
  );

  GameDetailModel.fromJson(Map<String, dynamic> json)
      : id = GameModel.parseInt(json['id']),
        title = GameModel.parseString(json['title']),
        thumbnail = GameModel.parseString(json['thumbnail']),
        status = GameModel.parseString(json['status']),
        shortDescription = GameModel.parseString(json['short_description']),
        description = GameModel.parseString(json['description'])
            .replaceAll('\r\n', '\n')
            .replaceAll('\r', '\n'),
        gameUrl = GameModel.parseString(json['game_url']),
        genre = GameModel.parseString(json['genre']),
        platform = GameModel.parseString(json['platform']),
        publisher = GameModel.parseString(json['publisher']),
        developer = GameModel.parseString(json['developer']),
        releaseDate = GameModel.parseString(json['release_date']),
        profileUrl = GameModel.parseString(json['freetogame_profile_url']),
        requirements = json['minimum_system_requirements'] is Map
            ? SystemRequirements.fromJson(Map<String, dynamic>.from(
                json['minimum_system_requirements'] as Map))
            : null,
        screenshots = json['screenshots'] is List
            ? (json['screenshots'] as List)
                .whereType<Map>()
                .map((item) => GameModel.parseString(item['image']))
                .where((url) => url.isNotEmpty)
                .toList()
            : <String>[];

  GameModel toGameModel() => GameModel(
        id,
        title,
        thumbnail,
        shortDescription,
        gameUrl,
        genre,
        platform,
        publisher,
        developer,
        releaseDate,
        profileUrl,
      );
}

class SystemRequirements {
  final String os;
  final String processor;
  final String memory;
  final String graphics;
  final String storage;

  SystemRequirements(
      this.os, this.processor, this.memory, this.graphics, this.storage);

  SystemRequirements.fromJson(Map<String, dynamic> json)
      : os = GameModel.parseString(json['os']),
        processor = GameModel.parseString(json['processor']),
        memory = GameModel.parseString(json['memory']),
        graphics = GameModel.parseString(json['graphics']),
        storage = GameModel.parseString(json['storage']);

  List<MapEntry<String, String>> get items => [
        MapEntry('Sistema operacional', os),
        MapEntry('Processador', processor),
        MapEntry('Memória', memory),
        MapEntry('Placa de vídeo', graphics),
        MapEntry('Armazenamento', storage),
      ].where((item) => item.value.isNotEmpty && item.value != '?').toList();

  bool get isEmpty => items.isEmpty;
}
