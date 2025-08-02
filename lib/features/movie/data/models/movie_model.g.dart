// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MovieModelAdapter extends TypeAdapter<MovieModel> {
  @override
  final int typeId = 0;

  @override
  MovieModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MovieModel(
      imdbID: fields[0] as String,
      title: fields[1] as String,
      year: fields[2] as String,
      poster: fields[3] as String,
      type: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MovieModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.imdbID)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.year)
      ..writeByte(3)
      ..write(obj.poster)
      ..writeByte(4)
      ..write(obj.type);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MovieDetailModelAdapter extends TypeAdapter<MovieDetailModel> {
  @override
  final int typeId = 1;

  @override
  MovieDetailModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MovieDetailModel(
      imdbID: fields[0] as String,
      title: fields[1] as String,
      year: fields[2] as String,
      rated: fields[3] as String,
      released: fields[4] as String,
      runtime: fields[5] as String,
      genre: fields[6] as String,
      director: fields[7] as String,
      writer: fields[8] as String,
      actors: fields[9] as String,
      plot: fields[10] as String,
      language: fields[11] as String,
      country: fields[12] as String,
      awards: fields[13] as String,
      poster: fields[14] as String,
      metascore: fields[15] as String,
      imdbRating: fields[16] as String,
      imdbVotes: fields[17] as String,
      type: fields[18] as String,
      dvd: fields[19] as String,
      boxOffice: fields[20] as String,
      production: fields[21] as String,
      website: fields[22] as String,
      response: fields[23] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MovieDetailModel obj) {
    writer
      ..writeByte(24)
      ..writeByte(0)
      ..write(obj.imdbID)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.year)
      ..writeByte(3)
      ..write(obj.rated)
      ..writeByte(4)
      ..write(obj.released)
      ..writeByte(5)
      ..write(obj.runtime)
      ..writeByte(6)
      ..write(obj.genre)
      ..writeByte(7)
      ..write(obj.director)
      ..writeByte(8)
      ..write(obj.writer)
      ..writeByte(9)
      ..write(obj.actors)
      ..writeByte(10)
      ..write(obj.plot)
      ..writeByte(11)
      ..write(obj.language)
      ..writeByte(12)
      ..write(obj.country)
      ..writeByte(13)
      ..write(obj.awards)
      ..writeByte(14)
      ..write(obj.poster)
      ..writeByte(15)
      ..write(obj.metascore)
      ..writeByte(16)
      ..write(obj.imdbRating)
      ..writeByte(17)
      ..write(obj.imdbVotes)
      ..writeByte(18)
      ..write(obj.type)
      ..writeByte(19)
      ..write(obj.dvd)
      ..writeByte(20)
      ..write(obj.boxOffice)
      ..writeByte(21)
      ..write(obj.production)
      ..writeByte(22)
      ..write(obj.website)
      ..writeByte(23)
      ..write(obj.response);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieDetailModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
