/// Jogo retornado pela listagem: GET /games
class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String profileUrl;

  GameModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.profileUrl,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: toInt(json['id']),
      title: toStr(json['title']),
      thumbnail: toStr(json['thumbnail']),
      shortDescription: toStr(json['short_description']),
      gameUrl: toStr(json['game_url']),
      genre: toStr(json['genre']),
      platform: toStr(json['platform']),
      publisher: toStr(json['publisher']),
      developer: toStr(json['developer']),
      releaseDate: toStr(json['release_date']),
      profileUrl: toStr(json['freetogame_profile_url']),
    );
  }

  /// Usado para salvar os favoritos localmente (GetStorage).
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'thumbnail': thumbnail,
        'short_description': shortDescription,
        'game_url': gameUrl,
        'genre': genre,
        'platform': platform,
        'publisher': publisher,
        'developer': developer,
        'release_date': releaseDate,
        'freetogame_profile_url': profileUrl,
      };

  static int toInt(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;

  static String toStr(dynamic v) => v == null ? '' : v.toString().trim();
}
