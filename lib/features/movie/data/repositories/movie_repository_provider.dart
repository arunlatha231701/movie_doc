import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/features/movie/data/datasources/movie_local_data_source.dart';
import 'package:moviedoc/features/movie/data//datasources/movie_remote_data_source.dart';
import 'package:moviedoc/features/movie/data/repositories/movie_repository_impl.dart';

final movieRepositoryProvider = Provider<MovieRepositoryImpl>((ref) {
  return MovieRepositoryImpl(
    remoteDataSource: ref.read(movieRemoteDataSourceProvider),
    localDataSource: ref.read(movieLocalDataSourceProvider),
  );
});