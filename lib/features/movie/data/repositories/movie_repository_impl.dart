import 'package:moviedoc/core/errors/failures.dart';
import 'package:moviedoc/core/utils/either.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_entity.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/features/movie/domain/repositories/movie_repository.dart';
import 'package:moviedoc/features/movie/data/datasources/movie_remote_data_source.dart';
import 'package:moviedoc/features/movie/data//datasources/movie_local_data_source.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<MovieEntity>>> searchMovies(String query, {int page = 1}) async {
    try {

      if (page == 1) {
        final cachedMovies = await localDataSource.getCachedMovies(query);
        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          return Right(cachedMovies.map((model) => model.toEntity()).toList());
        }
      }


      final remoteMovies = await remoteDataSource.searchMovies(query, page: page);


      if (page == 1) {
        await localDataSource.cacheMovies(query, remoteMovies);
      }

      return Right(remoteMovies.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, MovieDetailEntity>> getMovieDetails(String imdbID) async {
    try {

      final cachedDetail = await localDataSource.getCachedMovieDetail(imdbID);
      if (cachedDetail != null) {
        return Right(cachedDetail.toEntity());
      }


      final remoteDetail = await remoteDataSource.getMovieDetails(imdbID);


      await localDataSource.cacheMovieDetail(remoteDetail);

      return Right(remoteDetail.toEntity());
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}