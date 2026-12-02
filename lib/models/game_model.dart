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

  GameModel(
    this.id,
    this.title,
    this.thumbnail,
    this.shortDescription,
    this.gameUrl,
    this.genre,
    this.platform,
    this.publisher,
    this.developer,
    this.releaseDate,
    this.profileUrl,
  );

  GameModel.fromJson(Map<String, dynamic> json)
      : id = parseInt(json['id']),
        title = parseString(json['title']),
        thumbnail = parseString(json['thumbnail']),
        shortDescription = parseString(json['short_description']),
        gameUrl = parseString(json['game_url']),
        genre = parseString(json['genre']),
        platform = parseString(json['platform']),
        publisher = parseString(json['publisher']),
        developer = parseString(json['developer']),
        releaseDate = parseString(json['release_date']),
        profileUrl = parseString(json['freetogame_profile_url']);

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

  static int parseInt(dynamic value) =>
      value is int ? value : int.tryParse('$value') ?? 0;

  static String parseString(dynamic value) =>
      value == null ? '' : value.toString().trim();
}
