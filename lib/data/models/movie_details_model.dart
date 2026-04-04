import '../../domain/entities/movie_details.dart';

class MovieDetailsModel extends MovieDetails {
  MovieDetailsModel({
    required super.id,
    required super.title,
    required super.overview,
    required super.posterPath,
    required super.backdropPath,
    required super.voteAverage,
    required super.releaseDate,
    required super.genres,
    required super.cast,
    super.trailerKey,
  });

  factory MovieDetailsModel.fromJson(Map<String, dynamic> json) {
    var genresList = (json['genres'] as List?)?.map((e) => Genre(id: e['id'], name: e['name'])).toList() ?? [];
    
    var castList = (json['credits']?['cast'] as List?)?.take(15).map((e) => CastMember(
      id: e['id'], 
      name: e['name'], 
      character: e['character'], 
      profilePath: e['profile_path'])
    ).toList() ?? [];

    String? trailerKey;
    final videos = json['videos']?['results'] as List?;
    if (videos != null && videos.isNotEmpty) {
      // Find the first official trailer on YouTube, otherwise fallback to any video
      var trailer = videos.firstWhere(
        (v) => v['type'] == 'Trailer' && v['site'] == 'YouTube', 
        orElse: () => videos.first,
      );
      if (trailer != null && trailer['site'] == 'YouTube') {
          trailerKey = trailer['key'];
      }
    }

    return MovieDetailsModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
      genres: genresList,
      cast: castList,
      trailerKey: trailerKey,
    );
  }
}
