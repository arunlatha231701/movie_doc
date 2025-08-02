import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:moviedoc/features/movie/data/models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<List<MovieModel>?> getCachedMovies(String query);
  Future<void> cacheMovies(String query, List<MovieModel> movies);
  Future<MovieDetailModel?> getCachedMovieDetail(String imdbID);
  Future<void> cacheMovieDetail(MovieDetailModel movieDetail);
}

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  @override
  Future<List<MovieModel>?> getCachedMovies(String query) async {
    final box = await Hive.openBox<MovieModel>('movies');
    final cachedMovies = box.values.where((movie) => movie.title.toLowerCase().contains(query.toLowerCase())).toList();
    return cachedMovies.isNotEmpty ? cachedMovies : null;
  }

  @override
  Future<void> cacheMovies(String query, List<MovieModel> movies) async {
    final box = await Hive.openBox<MovieModel>('movies');
    await box.clear();
    await box.addAll(movies);
  }

  @override
  Future<MovieDetailModel?> getCachedMovieDetail(String imdbID) async {
    final box = await Hive.openBox<MovieDetailModel>('movieDetails');
    return box.get(imdbID);
  }

  @override
  Future<void> cacheMovieDetail(MovieDetailModel movieDetail) async {
    final box = await Hive.openBox<MovieDetailModel>('movieDetails');
    await box.put(movieDetail.imdbID, movieDetail);
  }
}

final movieLocalDataSourceProvider = Provider<MovieLocalDataSource>((ref) {
  return MovieLocalDataSourceImpl();
});