import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/core/errors/failures.dart';
import 'package:moviedoc/core/utils/either.dart';
import 'package:moviedoc/features/movie/data/repositories/movie_repository_provider.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_entity.dart';
import 'package:moviedoc/features/movie/domain/repositories/movie_repository.dart';

class SearchMovies {
  final MovieRepository repository;

  SearchMovies(this.repository);

  Future<Either<Failure, List<MovieEntity>>> execute(String query, {int page = 1}) async {
    return await repository.searchMovies(query, page: page);
  }
}

final searchMoviesProvider = Provider<SearchMovies>((ref) {
  return SearchMovies(ref.read(movieRepositoryProvider));
});