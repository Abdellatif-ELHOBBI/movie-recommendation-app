import 'movie.dart';

class CastMember {
  final int id;
  final String name;
  final String character;
  final String? profilePath;

  CastMember({required this.id, required this.name, required this.character, this.profilePath});
}

class Genre {
  final int id;
  final String name;

  Genre({required this.id, required this.name});
}

class MovieDetails extends Movie {
  final List<Genre> genres;
  final List<CastMember> cast;
  final String? trailerKey;

  MovieDetails({
    required super.id,
    required super.title,
    required super.overview,
    required super.posterPath,
    required super.backdropPath,
    required super.voteAverage,
    required super.releaseDate,
    required this.genres,
    required this.cast,
    this.trailerKey,
  });
}
