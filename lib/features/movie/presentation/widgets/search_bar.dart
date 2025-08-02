import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/features/movie/presentation/pages/movie_detail_page.dart';
import 'package:moviedoc/features/movie/presentation/providers/movie_provider.dart';

class MovieSearchDelegate extends SearchDelegate {
  final MovieNotifier notifier;

  MovieSearchDelegate(this.notifier);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear, color: Colors.amber),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        )
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.amber),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) {
    notifier.executeSearch(query);
    return Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(movieProvider);
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          );
        }
        if (state.error.isNotEmpty) {
          return Center(
            child: Text(
              state.error,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }
        return _buildMovieGrid(state, context);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container(
      color: Colors.black,
      child: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.trending_up, color: Colors.amber),
            title: Text(
              'Trending Movies',
              style: TextStyle(color: Colors.white.withOpacity(0.9)),
            ),
            onTap: () {
              notifier.loadTrendingMovies();
              close(context, null);
            },
          ),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: Text(
              'Popular Movies',
              style: TextStyle(color: Colors.white.withOpacity(0.9)),
            ),
            onTap: () {
              notifier.loadPopularMovies();
              close(context, null);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMovieGrid(MovieState state, BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    return NotificationListener<ScrollNotification>(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isPortrait ? 2 : 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isPortrait ? 0.65 : 0.8,
        ),
        itemCount: state.movies.length,
        itemBuilder: (context, index) {
          final movie = state.movies[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailPage(
                  imdbID: movie.imdbID,
                  heroTag: 'search-${movie.imdbID}',
                ),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: movie.poster != 'N/A'
                        ? movie.poster
                        : 'https://via.placeholder.com/300x450?text=No+Poster',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
