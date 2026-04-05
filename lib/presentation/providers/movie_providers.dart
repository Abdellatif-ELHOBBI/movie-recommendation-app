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

final personalizedRecommendationsProvider = FutureProvider<List<Movie>>((ref) async {
  final watchlist = await ref.watch(watchlistProvider.future);
  final repository = ref.watch(movieRepositoryProvider);
  
  if (watchlist.isEmpty) {
    // S'il n'y a pas de films, retourner les tendances actuelles par défaut
    return repository.getTrendingMovies();
  }

  // Prendre jusqu'à 2 films aléatoirement de la watchlist
  final listToUse = watchlist.toList()..shuffle();
  final sample = listToUse.take(2).toList();
  
  final List<Movie> recommended = [];
  for (var movie in sample) {
    try {
      final recs = await repository.getMovieRecommendations(movie.id);
      recommended.addAll(recs);
    } catch (e) {
      // Ignorer l'erreur pour ce film
    }
  }

  // Filtrer les doublons et les films déjà dans la watchlist
  final watchlistIds = watchlist.map((e) => e.id).toSet();
  final uniqueRecs = <int, Movie>{};
  
  for (var movie in recommended) {
    if (!watchlistIds.contains(movie.id)) {
      uniqueRecs[movie.id] = movie;
    }
  }

  final results = uniqueRecs.values.toList()..shuffle();
  return results;
});
