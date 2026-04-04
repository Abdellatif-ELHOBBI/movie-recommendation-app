import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/movie.dart';
import 'movie_providers.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchYearNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void setYear(String? year) => state = year;
}

final searchYearProvider = NotifierProvider<SearchYearNotifier, String?>(SearchYearNotifier.new);

class SearchGenreNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void setGenre(int? genreId) => state = genreId;
}

final searchGenreProvider = NotifierProvider<SearchGenreNotifier, int?>(SearchGenreNotifier.new);

final searchMoviesProvider = FutureProvider<List<Movie>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final year = ref.watch(searchYearProvider);
  final genreId = ref.watch(searchGenreProvider);
  
  final repository = ref.watch(movieRepositoryProvider);
  List<Movie> results = [];

  var didDispose = false;
  ref.onDispose(() => didDispose = true);

  if (query.isNotEmpty) {
      // 1. Recherche par mot clef
      await Future.delayed(const Duration(milliseconds: 500));
      if (didDispose) throw Exception('Cancelled');
      results = await repository.searchMovies(query);
  } else if (genreId != null) {
      // 2. Ou bien découverte par Genre (Si la barre de recherche est vide)
      results = await repository.searchByGenre(genreId);
  } else {
      return []; // Ni requete, ni genre séléctionné
  }
  
  if (year != null && year.isNotEmpty) {
    return results.where((m) => m.releaseDate.startsWith(year)).toList();
  }
  
  return results;
});
