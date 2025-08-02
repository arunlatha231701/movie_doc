import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviedoc/core/network/dio_client.dart';
import 'package:moviedoc/core/constants/app_constants.dart';
import 'package:moviedoc/features/movie/data/models/movie_model.dart';


abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> searchMovies(String query, {int page = 1});
  Future<MovieDetailModel> getMovieDetails(String imdbID);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final Dio dio;

  MovieRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<MovieModel>> searchMovies(String query, {int page = 1}) async {
    final response = await dio.get('', queryParameters: {
      's': query,
      'page': page,
      'apikey': AppConstants.apiKey,
    });

    if (response.statusCode == 200) {
      if (response.data['Response'] == 'True') {
        return (response.data['Search'] as List)
            .map((movie) => MovieModel.fromJson(movie))
            .toList();
      } else {
        throw Exception(response.data['Error']);
      }
    } else {
      throw Exception('Failed to load movies');
    }
  }

  @override
  Future<MovieDetailModel> getMovieDetails(String imdbID) async {
    final response = await dio.get('', queryParameters: {
      'i': imdbID,
      'apikey': AppConstants.apiKey,
    });

    if (response.statusCode == 200) {
      if (response.data['Response'] == 'True') {
        return MovieDetailModel.fromJson(response.data);
      } else {
        throw Exception(response.data['Error']);
      }
    } else {
      throw Exception('Failed to load movie details');
    }
  }
}

final movieRemoteDataSourceProvider = Provider<MovieRemoteDataSource>((ref) {
  return MovieRemoteDataSourceImpl(dio: ref.read(dioClientProvider));
});