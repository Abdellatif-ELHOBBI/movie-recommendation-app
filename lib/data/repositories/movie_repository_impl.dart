import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/tmdb_remote_data_source.dart';
import '../models/movie_details_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  final TMDBRemoteDataSource remoteDataSource;

  MovieRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Movie>> getPopularMovies() async {
    return await remoteDataSource.getPopularMovies();
  }

  @override
  Future<List<Movie>> getTrendingMovies() async {
    return await remoteDataSource.getTrendingMovies();
  }

  @override
  Future<List<Movie>> getTrendingTvSeries() async {
    return await remoteDataSource.getTrendingTvSeries();
  }

  @override
  Future<List<Movie>> getMovieRecommendations(int movieId) async {
    return await remoteDataSource.getMovieRecommendations(movieId);
  }

  @override
  Future<List<Movie>> searchByGenre(int genreId) async {
    return await remoteDataSource.searchByGenre(genreId);
  }

  @override
  Future<List<Map<String, dynamic>>> getMovieReviews(int movieId) async {
    return await remoteDataSource.getMovieReviews(movieId);
  }

  @override
  Future<List<Movie>> searchMovies(String query) async {
    return await remoteDataSource.searchMovies(query);
  }

  @override
  Future<MovieDetails> getMovieDetails(int id) async {
    final data = await remoteDataSource.getMovieDetails(id);
    return MovieDetailsModel.fromJson(data);
  }
}
