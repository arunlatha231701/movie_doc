import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/features/movie/data/repositories/movie_repository_provider.dart';
import 'package:moviedoc/core/errors/failures.dart';
import 'package:moviedoc/core/utils/either.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/features/movie/domain/repositories/movie_repository.dart';

class GetMovieDetail {
  final MovieRepository repository;

  GetMovieDetail(this.repository);

  Future<Either<Failure, MovieDetailEntity>> call(String imdbID) async {
    return await repository.getMovieDetails(imdbID);
  }
}

final getMovieDetailProvider = Provider<GetMovieDetail>((ref) {
  return GetMovieDetail(ref.read(movieRepositoryProvider));
});