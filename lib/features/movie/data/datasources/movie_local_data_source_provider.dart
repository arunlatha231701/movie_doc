import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/features/movie/data/datasources/movie_local_data_source.dart';

final movieLocalDataSourceProvider = Provider<MovieLocalDataSource>((ref) {
  return MovieLocalDataSourceImpl();
});