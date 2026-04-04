import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/config/api_constants.dart';
import '../providers/movie_providers.dart';

class MovieDetailsScreen extends ConsumerStatefulWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  ConsumerState<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends ConsumerState<MovieDetailsScreen> {
  YoutubePlayerController? _youtubeController;

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movieDetailsAsync = ref.watch(movieDetailsProvider(widget.movieId));

    return Scaffold(
      body: movieDetailsAsync.when(
        data: (movie) {
          if (movie.trailerKey != null && _youtubeController == null) {
            _youtubeController = YoutubePlayerController(
              initialVideoId: movie.trailerKey!,
              flags: const YoutubePlayerFlags(
                autoPlay: false,
                mute: false,
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: '${ApiConstants.tmdbImageBaseUrl}${movie.backdropPath}',
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Theme.of(context).colorScheme.surface, // Adapts to theme
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'Epilogue'),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Color(0xFFFFC107), size: 20),
                          const SizedBox(width: 4),
                          Text(
                            movie.voteAverage.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          // Bouton Watchlist
                          IconButton(
                            icon: const Icon(Icons.bookmark_border),
                            onPressed: () async {
                              await ref.read(localDataSourceProvider).saveMovieToWatchlist(movie);
                              ref.invalidate(watchlistProvider);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Film ajouté à la watchlist')),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: movie.genres
                            .map((g) => Chip(
                                  label: Text(g.name),
                                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Synopsis',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Epilogue'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.overview,
                        style: const TextStyle(fontSize: 16, fontFamily: 'Manrope'),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Casting',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Epilogue'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movie.cast.length,
                          itemBuilder: (context, index) {
                            final cast = movie.cast[index];
                            return Container(
                              width: 80,
                              margin: const EdgeInsets.only(right: 12),
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 35,
                                    backgroundImage: cast.profilePath != null
                                        ? CachedNetworkImageProvider('${ApiConstants.tmdbImageBaseUrl}${cast.profilePath}')
                                        : null,
                                    child: cast.profilePath == null ? const Icon(Icons.person) : null,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    cast.name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_youtubeController != null) ...[
                        const Text(
                          'Bande-annonce',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Epilogue'),
                        ),
                        const SizedBox(height: 16),
                        YoutubePlayer(
                          controller: _youtubeController!,
                          showVideoProgressIndicator: true,
                        ),
                        const SizedBox(height: 40),
                      ],
                      const Text(
                        'Films Similaires',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Epilogue'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: ref.watch(movieRecommendationsProvider(widget.movieId)).when(
                          data: (recommendations) {
                            if (recommendations.isEmpty) return const Text('Aucune recommandation.');
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: recommendations.length,
                              itemBuilder: (context, index) {
                                // En utilisant un format un peu plus petit
                                final rec = recommendations[index];
                                return GestureDetector(
                                  onTap: () {
                                    // Navigator push to essentially reset the details screen
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(builder: (context) => MovieDetailsScreen(movieId: rec.id)),
                                    );
                                  },
                                  child: Container(
                                    width: 120,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: rec.posterPath.isNotEmpty
                                              ? CachedNetworkImage(
                                                  imageUrl: '${ApiConstants.tmdbImageBaseUrl}${rec.posterPath}',
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                )
                                              : Container(color: Colors.grey),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          rec.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Text('Erreur: $err', style: const TextStyle(color: Colors.white54)),
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // 💬 AVIS & REVIEWS
                      const Text(
                        'Avis des Spectateurs',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Epilogue', color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      ref.watch(movieReviewsProvider(widget.movieId)).when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return const Text('Aucun avis pour le moment.', style: TextStyle(color: Colors.white54));
                          }
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: reviews.length > 5 ? 5 : reviews.length, // Limité aux 5 premiers avis
                            itemBuilder: (context, index) {
                              final review = reviews[index];
                              final author = review['author'] ?? 'Anonyme';
                              final content = review['content'] ?? '';
                              final rating = review['author_details']?['rating'];
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: Theme.of(context).colorScheme.primary,
                                          child: Text(author.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            author,
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                          ),
                                        ),
                                        if (rating != null) ...[
                                          const Icon(Icons.star, color: Colors.amber, size: 16),
                                          const SizedBox(width: 4),
                                          Text('$rating/10', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                                        ]
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      content,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => const Text('Impossible de charger les avis', style: TextStyle(color: Colors.white54)),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}
