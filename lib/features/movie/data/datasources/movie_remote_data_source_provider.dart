import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/features/movie/data/datasources/movie_remote_data_source.dart';
import 'package:moviedoc/core/network/dio_client.dart';

final movieRemoteDataSourceProvider = Provider<MovieRemoteDataSource>((ref) {
  return MovieRemoteDataSourceImpl(dio: ref.read(dioClientProvider));
});