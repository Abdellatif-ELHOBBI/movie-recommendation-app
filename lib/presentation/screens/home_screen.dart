import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/movie_providers.dart';
import '../providers/theme_provider.dart';
import '../widgets/movie_card.dart';
import '../widgets/shimmer_movie_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popularMoviesAsync = ref.watch(popularMoviesProvider);
    final trendingMoviesAsync = ref.watch(trendingMoviesProvider);
    final trendingTvSeriesAsync = ref.watch(trendingTvSeriesProvider);
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CineGraph Discovery',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Epilogue',
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
          )
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Films Populaires',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Epilogue',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: popularMoviesAsync.when(
                  data: (movies) => ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      return MovieCard(movie: movies[index]);
                    },
                  ),
                  loading: () => const ShimmerMovieList(),
                  error: (error, stack) => Center(child: Text('Erreur: $error')),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Tendances Actuelles',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Epilogue',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: trendingMoviesAsync.when(
                  data: (movies) => ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      return MovieCard(movie: movies[index]);
                    },
                  ),
                  loading: () => const ShimmerMovieList(),
                  error: (error, stack) => Center(child: Text('Erreur: $error')),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Séries TV',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Epilogue',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: trendingTvSeriesAsync.when(
                  data: (series) => ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: series.length,
                    itemBuilder: (context, index) {
                      return MovieCard(movie: series[index]);
                    },
                  ),
                  loading: () => const ShimmerMovieList(),
                  error: (error, stack) => Center(child: Text('Erreur: $error')),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
