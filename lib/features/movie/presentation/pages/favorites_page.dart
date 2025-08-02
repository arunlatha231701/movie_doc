import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moviedoc/features/movie/presentation/providers/movie_provider.dart';
import 'package:moviedoc/features/movie/presentation/pages/movie_detail_page.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(movieProvider);
    final bookmarkedMovies = state.bookmarkedMovies;
    final allMovies = state.movies;

    final favoriteMovies = allMovies.where((movie) =>
        bookmarkedMovies.contains(movie.imdbID)).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'My Favorites',
          style: GoogleFonts.bebasNeue(letterSpacing: 1.5),
        ),
      ),
      body: favoriteMovies.isEmpty
          ? Center(
        child: Text(
          'No favorites yet',
          style: GoogleFonts.roboto(color: Colors.white54, fontSize: 18),
        ),
      )
          : ListView.builder(
        itemCount: favoriteMovies.length,
        itemBuilder: (context, index) {
          final movie = favoriteMovies[index];
          return ListTile(
            leading: Image.network(
              movie.poster,
              width: 50,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.error, color: Colors.white),
            ),
            title: Text(movie.title, style:
            const TextStyle(color: Colors.white)),
            subtitle: Text(movie.year, style:
            const TextStyle(color: Colors.white54)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailPage(imdbID: movie.imdbID),
              ),
            ),
          );
        },
      ),
    );
  }
}