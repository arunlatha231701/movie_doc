import 'package:equatable/equatable.dart';

class MovieEntity extends Equatable {
  final String imdbID;
  final String title;
  final String year;
  final String poster;
  final String type;

  const MovieEntity({
    required this.imdbID,
    required this.title,
    required this.year,
    required this.poster,
    required this.type,
  });

  @override
  List<Object?> get props => [imdbID, title, year, poster, type];
}

