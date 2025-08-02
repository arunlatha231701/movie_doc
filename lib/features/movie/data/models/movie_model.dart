import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_entity.dart';

part 'movie_model.g.dart';

@HiveType(typeId: 0)
class MovieModel extends Equatable {
  @HiveField(0)
  final String imdbID;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String year;
  @HiveField(3)
  final String poster;
  @HiveField(4)
  final String type;

  const MovieModel({
    required this.imdbID,
    required this.title,
    required this.year,
    required this.poster,
    required this.type,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      imdbID: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      poster: json['Poster'] ?? '',
      type: json['Type'] ?? '',
    );
  }

  // Convert to Entity
  MovieEntity toEntity() => MovieEntity(
    imdbID: imdbID,
    title: title,
    year: year,
    poster: poster,
    type: type,
  );

  @override
  List<Object?> get props => [imdbID, title, year, poster, type];
}

@HiveType(typeId: 1)
class MovieDetailModel extends Equatable {
  @HiveField(0)
  final String imdbID;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String year;
  @HiveField(3)
  final String rated;
  @HiveField(4)
  final String released;
  @HiveField(5)
  final String runtime;
  @HiveField(6)
  final String genre;
  @HiveField(7)
  final String director;
  @HiveField(8)
  final String writer;
  @HiveField(9)
  final String actors;
  @HiveField(10)
  final String plot;
  @HiveField(11)
  final String language;
  @HiveField(12)
  final String country;
  @HiveField(13)
  final String awards;
  @HiveField(14)
  final String poster;
  @HiveField(15)
  final String metascore;
  @HiveField(16)
  final String imdbRating;
  @HiveField(17)
  final String imdbVotes;
  @HiveField(18)
  final String type;
  @HiveField(19)
  final String dvd;
  @HiveField(20)
  final String boxOffice;
  @HiveField(21)
  final String production;
  @HiveField(22)
  final String website;
  @HiveField(23)
  final String response;

  const MovieDetailModel({
    required this.imdbID,
    required this.title,
    required this.year,
    required this.rated,
    required this.released,
    required this.runtime,
    required this.genre,
    required this.director,
    required this.writer,
    required this.actors,
    required this.plot,
    required this.language,
    required this.country,
    required this.awards,
    required this.poster,
    required this.metascore,
    required this.imdbRating,
    required this.imdbVotes,
    required this.type,
    required this.dvd,
    required this.boxOffice,
    required this.production,
    required this.website,
    required this.response,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    return MovieDetailModel(
      imdbID: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      rated: json['Rated'] ?? '',
      released: json['Released'] ?? '',
      runtime: json['Runtime'] ?? '',
      genre: json['Genre'] ?? '',
      director: json['Director'] ?? '',
      writer: json['Writer'] ?? '',
      actors: json['Actors'] ?? '',
      plot: json['Plot'] ?? '',
      language: json['Language'] ?? '',
      country: json['Country'] ?? '',
      awards: json['Awards'] ?? '',
      poster: json['Poster'] ?? '',
      metascore: json['Metascore'] ?? '',
      imdbRating: json['imdbRating'] ?? '',
      imdbVotes: json['imdbVotes'] ?? '',
      type: json['Type'] ?? '',
      dvd: json['DVD'] ?? '',
      boxOffice: json['BoxOffice'] ?? '',
      production: json['Production'] ?? '',
      website: json['Website'] ?? '',
      response: json['Response'] ?? '',
    );
  }

  // Convert to Entity
  MovieDetailEntity toEntity() => MovieDetailEntity(
    imdbID: imdbID,
    title: title,
    year: year,
    rated: rated,
    released: released,
    runtime: runtime,
    genre: genre,
    director: director,
    writer: writer,
    actors: actors,
    plot: plot,
    language: language,
    country: country,
    awards: awards,
    poster: poster,
    metascore: metascore,
    imdbRating: imdbRating,
    imdbVotes: imdbVotes,
    type: type,
    dvd: dvd,
    boxOffice: boxOffice,
    production: production,
    website: website,
    response: response,
  );

  @override
  List<Object?> get props => [
    imdbID,
    title,
    year,
    rated,
    released,
    runtime,
    genre,
    director,
    writer,
    actors,
    plot,
    language,
    country,
    awards,
    poster,
    metascore,
    imdbRating,
    imdbVotes,
    type,
    dvd,
    boxOffice,
    production,
    website,
    response,
  ];
}