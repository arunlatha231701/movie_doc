import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/core/errors/failures.dart';
import 'package:moviedoc/core/utils/either.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<Either<Failure, List<MovieEntity>>> searchMovies(String query, {int page = 1});
  Future<Either<Failure, MovieDetailEntity>> getMovieDetails(String imdbID);
}