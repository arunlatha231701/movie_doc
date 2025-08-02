import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_entity.dart';
import 'package:moviedoc/features/movie/domain/usecases/get_movie_detail.dart';
import 'package:moviedoc/features/movie/domain/usecases/search_movies.dart';

enum MovieDisplayMode { trending, popular, search }

final movieProvider = StateNotifierProvider<MovieNotifier, MovieState>((ref) {
  return MovieNotifier(
    searchMoviesUseCase: ref.read(searchMoviesProvider),
    getMovieDetail: ref.read(getMovieDetailProvider),
  );
});

class MovieNotifier extends StateNotifier<MovieState> {
  final SearchMovies searchMoviesUseCase;
  final GetMovieDetail getMovieDetail;
  MovieDisplayMode _displayMode = MovieDisplayMode.trending;
  String _currentQuery = '';

  MovieNotifier({
    required this.searchMoviesUseCase,
    required this.getMovieDetail,
  }) : super(MovieState()) {
    _loadInitialMovies();
  }

  Future<void> loadMoreMovies() async {
    if (state.isLoadingMore || state.hasReachedMax) return;

    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.currentPage + 1;

    final result = await searchMoviesUseCase.execute(_currentQuery, page: nextPage);

    result.fold(
          (failure) => state = state.copyWith(
        isLoadingMore: false,
        error: failure.toString(),
      ),
          (newMovies) {
        if (newMovies.isEmpty) {
          state = state.copyWith(
            isLoadingMore: false,
            hasReachedMax: true,
          );
        } else {
          state = state.copyWith(
            isLoadingMore: false,
            movies: [...state.movies, ...newMovies],
            currentPage: nextPage,
            hasReachedMax: newMovies.length < 10,
          );
        }
      },
    );
  }

  Future<void> _loadInitialMovies() async {
    state = state.copyWith(isLoading: true);
    final result = await searchMoviesUseCase.execute('marvel');
    result.fold(
          (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.toString(),
      ),
          (movies) => state = state.copyWith(
        isLoading: false,
        movies: movies,
        displayMode: MovieDisplayMode.trending,
      ),
    );
  }

  Future<void> executeSearch(String query) async {
    if (query.isEmpty) return;

    _currentQuery = query;
    _displayMode = MovieDisplayMode.search;
    state = state.copyWith(
      isLoading: true,
      error: '',
      currentPage: 1,
      hasReachedMax: false,
    );

    final result = await searchMoviesUseCase.execute(query);
    result.fold(
          (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.toString(),
      ),
          (movies) async {
        await _saveLastSearch(query);
        state = state.copyWith(
          isLoading: false,
          movies: movies,
          displayMode: MovieDisplayMode.search,
          hasReachedMax: movies.isEmpty || movies.length < 10,
        );
      },
    );
  }

  Future<void> loadPopularMovies() async {
    _displayMode = MovieDisplayMode.popular;
    state = state.copyWith(isLoading: true);

    final result = await searchMoviesUseCase.execute('popular');
    result.fold(
          (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.toString(),
      ),
          (movies) => state = state.copyWith(
        isLoading: false,
        movies: movies,
        displayMode: MovieDisplayMode.popular,
      ),
    );
  }

  Future<void> loadTrendingMovies() async {
    _displayMode = MovieDisplayMode.trending;
    _currentQuery = 'marvel';
    state = state.copyWith(
      isLoading: true,
      currentPage: 1,
      hasReachedMax: false,
    );

    final result = await searchMoviesUseCase.execute('marvel');
    result.fold(
          (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.toString(),
      ),
          (movies) => state = state.copyWith(
        isLoading: false,
        movies: movies,
        displayMode: MovieDisplayMode.trending,
        hasReachedMax: movies.isEmpty || movies.length < 10,
      ),
    );
  }

  Future<void> _saveLastSearch(String query) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastSearch', query);
  }

  Future<String?> getLastSearch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('lastSearch');
  }
  Future<void> clearLastSearch() async {

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('lastSearch');

    await loadTrendingMovies();
  }
  Future<void> getMovieDetails(String imdbID) async {
    state = state.copyWith(
      isLoadingDetail: true,
      errorDetail: '',
    );

    final result = await getMovieDetail(imdbID);

    result.fold(
          (failure) {
        state = state.copyWith(
          isLoadingDetail: false,
          errorDetail: failure.toString(),
        );
      },
          (movieDetail) {
        state = state.copyWith(
          isLoadingDetail: false,
          movieDetail: movieDetail,
        );
      },
    );
  }
  Future<void> toggleBookmark(String imdbID) async {
    final box = await Hive.openBox<String>('bookmarks');
    if (state.bookmarkedMovies.contains(imdbID)) {
      await box.delete(imdbID);
      state = state.copyWith(
        bookmarkedMovies: List.from(state.bookmarkedMovies)..remove(imdbID),
      );
    } else {
      await box.put(imdbID, imdbID);
      state = state.copyWith(
        bookmarkedMovies: List.from(state.bookmarkedMovies)..add(imdbID),
      );
    }
  }
  Future<void> loadBookmarks() async {
    final box = await Hive.openBox<String>('bookmarks');
    state = state.copyWith(bookmarkedMovies: box.values.toList());
  }
}

class MovieState {
  final bool isLoading;
  final bool isLoadingMore;
  final String error;
  final List<MovieEntity> movies;
  final bool hasReachedMax;
  final int currentPage;
  final bool isLoadingDetail;
  final String errorDetail;
  final MovieDetailEntity? movieDetail;
  final MovieDisplayMode displayMode;
  final List<String> bookmarkedMovies;

  MovieState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error = '',
    this.movies = const [],
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.isLoadingDetail = false,
    this.errorDetail = '',
    this.movieDetail,
    this.displayMode = MovieDisplayMode.trending,
    this.bookmarkedMovies =const []
  });

  MovieState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    List<MovieEntity>? movies,
    bool? hasReachedMax,
    int? currentPage,
    bool? isLoadingDetail,
    String? errorDetail,
    MovieDetailEntity? movieDetail,
    MovieDisplayMode? displayMode,
    List<String>? bookmarkedMovies
  }) {
    return MovieState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error ?? this.error,
      movies: movies ?? this.movies,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      errorDetail: errorDetail ?? this.errorDetail,
      movieDetail: movieDetail ?? this.movieDetail,
      displayMode: displayMode ?? this.displayMode,
      bookmarkedMovies: bookmarkedMovies ?? this.bookmarkedMovies
    );
  }
}