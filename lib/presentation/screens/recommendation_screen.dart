import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/movie_providers.dart';
import '../widgets/movie_card.dart';

class RecommendationScreen extends ConsumerWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recoAsync = ref.watch(personalizedRecommendationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pour Vous', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: recoAsync.when(
          data: (movies) {
            if (movies.isEmpty) {
              return const Center(child: Text('Ajoutez des films à votre watchlist pour avoir des recommandations.'));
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
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFFF3D00))),
          error: (error, stack) => Center(child: Text('Erreur: $error', style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }
}
