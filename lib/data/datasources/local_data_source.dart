import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';
import '../../domain/entities/movie.dart';

class LocalDataSource {
  static const String watchlistKey = 'watchlist_movies';

  Future<void> saveMovieToWatchlist(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> currentList = prefs.getStringList(watchlistKey) ?? [];
    
    // Check if already exists
    if (!currentList.any((str) => MovieModel.fromJson(json.decode(str)).id == movie.id)) {
      final model = MovieModel(
        id: movie.id,
        title: movie.title,
        overview: movie.overview,
        posterPath: movie.posterPath,
        backdropPath: movie.backdropPath,
        voteAverage: movie.voteAverage,
        releaseDate: movie.releaseDate,
      );
      currentList.add(json.encode(model.toJson()));
      await prefs.setStringList(watchlistKey, currentList);
    }
  }

  Future<void> removeMovieFromWatchlist(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> currentList = prefs.getStringList(watchlistKey) ?? [];
    
    currentList.removeWhere((str) => MovieModel.fromJson(json.decode(str)).id == id);
    await prefs.setStringList(watchlistKey, currentList);
  }

  Future<List<Movie>> getWatchlistMovies() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> currentList = prefs.getStringList(watchlistKey) ?? [];
    
    return currentList.map((str) => MovieModel.fromJson(json.decode(str))).toList();
  }

  Future<bool> isMovieInWatchlist(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> currentList = prefs.getStringList(watchlistKey) ?? [];
    return currentList.any((str) => MovieModel.fromJson(json.decode(str)).id == id);
  }
}
