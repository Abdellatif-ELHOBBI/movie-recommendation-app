import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../data/datasources/tmdb_remote_data_source.dart';
import '../../data/repositories/movie_repository_impl.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../domain/entities/movie.dart';
import '../../data/datasources/local_data_source.dart';
import '../../domain/entities/movie_details.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  return http.Client();
});

final tmdbRemoteDataSourceProvider = Provider<TMDBRemoteDataSource>((ref) {
  return TMDBRemoteDataSourceImpl(client: ref.watch(httpClientProvider));
});

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return MovieRepositoryImpl(
    remoteDataSource: ref.watch(tmdbRemoteDataSourceProvider),
  );
});

final popularMoviesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getPopularMovies();
});

final trendingMoviesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getTrendingMovies();
});

final trendingTvSeriesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getTrendingTvSeries();
});

final movieRecommendationsProvider = FutureProvider.family<List<Movie>, int>((ref, movieId) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getMovieRecommendations(movieId);
});

final movieReviewsProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, movieId) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getMovieReviews(movieId);
});

final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource();
});

final watchlistProvider = FutureProvider<List<Movie>>((ref) async {
  final localDataSource = ref.watch(localDataSourceProvider);
  return localDataSource.getWatchlistMovies();
});

final movieDetailsProvider = FutureProvider.family<MovieDetails, int>((ref, id) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getMovieDetails(id);
});
