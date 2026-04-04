import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/search_provider.dart';
import '../widgets/movie_card.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchResultsAsync = ref.watch(searchMoviesProvider);
    final activeGenreId = ref.watch(searchGenreProvider);

    final Map<int, String> genres = {
      28: 'Action',
      35: 'Comédie',
      16: 'Animation',
      27: 'Horreur',
      878: 'Sci-Fi',
      10749: 'Romance',
    };

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Rechercher un film...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white54),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).setQuery(value);
          },
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (year) {
              ref.read(searchYearProvider.notifier).setYear(year == 'Tous' ? null : year);
            },
            itemBuilder: (context) => [
              'Tous', '2024', '2023', '2022', '2021', '2020', '2019'
            ].map((String choice) {
              return PopupMenuItem<String>(
                value: choice,
                child: Text(choice),
              );
            }).toList(),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: genres.length,
              itemBuilder: (context, index) {
                final genreId = genres.keys.elementAt(index);
                final genreName = genres.values.elementAt(index);
                final isSelected = activeGenreId == genreId;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(genreName),
                    selected: isSelected,
                    onSelected: (selected) {
                      ref.read(searchQueryProvider.notifier).setQuery('');
                      ref.read(searchGenreProvider.notifier).setGenre(selected ? genreId : null);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: searchResultsAsync.when(
                data: (movies) {
                  if (movies.isEmpty) {
                    return const Center(child: Text('Aucun résultat', style: TextStyle(color: Colors.white54)));
                  }
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      return MovieCard(movie: movies[index]);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Erreur: $error')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
