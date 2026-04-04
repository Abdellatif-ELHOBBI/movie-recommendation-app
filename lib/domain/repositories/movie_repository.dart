import '../entities/movie.dart';
import '../entities/movie_details.dart';

abstract class MovieRepository {
  Future<List<Movie>> getPopularMovies();
  Future<List<Movie>> getTrendingMovies();
  Future<List<Movie>> getTrendingTvSeries();
  Future<List<Movie>> getMovieRecommendations(int movieId);
  Future<List<Movie>> searchMovies(String query);
  Future<List<Movie>> searchByGenre(int genreId);
  Future<MovieDetails> getMovieDetails(int id);
  Future<List<Map<String, dynamic>>> getMovieReviews(int movieId);
}
