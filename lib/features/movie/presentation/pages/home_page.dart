import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:moviedoc/features/movie/presentation/providers/movie_provider.dart';
import 'package:moviedoc/features/movie/presentation/pages/movie_detail_page.dart';
import 'package:moviedoc/features/movie/presentation/pages/favorites_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSearchBar = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _checkLastSearch();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await ref.read(movieProvider.notifier).loadBookmarks();
    await ref.read(movieProvider.notifier).loadTrendingMovies();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;

    if (offset > 100 && !_showSearchBar) {
      setState(() => _showSearchBar = true);
    } else if (offset <= 100 && _showSearchBar) {
      setState(() => _showSearchBar = false);
    }

    if (_isBottom) {
      ref.read(movieProvider.notifier).loadMoreMovies();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  Future<void> _checkLastSearch() async {
    final lastSearch = await ref.read(movieProvider.notifier).getLastSearch();
    if (lastSearch != null && lastSearch.isNotEmpty) {
      _searchController.text = lastSearch;
      ref.read(movieProvider.notifier).executeSearch(lastSearch);
    }
  }

  Future<void> _clearSearchAndLoadTrending() async {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    await ref.read(movieProvider.notifier).clearLastSearch();
    await ref.read(movieProvider.notifier).loadTrendingMovies();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(movieProvider);
    final notifier = ref.read(movieProvider.notifier);
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Scaffold(
      backgroundColor: Colors.black,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification) {
            _onScroll();
          }
          return true;
        },
        child: RefreshIndicator(
          onRefresh: () async {
            if (state.displayMode == MovieDisplayMode.trending) {
              await notifier.loadTrendingMovies();
            } else if (state.displayMode == MovieDisplayMode.popular) {
              await notifier.loadPopularMovies();
            } else {
              await notifier.executeSearch(_searchController.text);
            }
          },
          color: Colors.amber,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                stretch: true,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: _buildAppBarContent(isPortrait),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.amber),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FavoritesPage()),
                    ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(30),
                  child: _buildAppBarBottom(),
                ),
              ),

              SliverPersistentHeader(
                pinned: true,
                delegate: _SearchBarDelegate(
                  showSearchBar: _showSearchBar,
                  searchController: _searchController,
                  searchFocusNode: _searchFocusNode,
                  onClear: _clearSearchAndLoadTrending,
                  onSearch: (query) => notifier.executeSearch(query),
                ),
              ),

              _buildContent(state, notifier, isPortrait),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarContent(bool isPortrait) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.black.withOpacity(0.5),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Movie Explorer',
              style: GoogleFonts.bebasNeue(
                color: Colors.white,
                fontSize: isPortrait ? 48 : 36,
                letterSpacing: 3,
                shadows: const [
                  Shadow(
                    blurRadius: 10.0,
                    color: Colors.black,
                    offset: Offset(2.0, 2.0),
                  )
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Discover your next favorite film',
              style: GoogleFonts.roboto(
                color: Colors.amber,
                fontSize: isPortrait ? 16 : 14,
              ),
            ),
            if (_searchController.text.isNotEmpty) const SizedBox(height: 16),
            if (_searchController.text.isNotEmpty)
              ElevatedButton(
                onPressed: _clearSearchAndLoadTrending,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 5,
                  shadowColor: Colors.amber.withOpacity(0.5),
                ),
                child: const Text('Show All Movies'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarBottom() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      height: 30,
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(MovieState state, MovieNotifier notifier, bool isPortrait) {
    if (state.isLoading && state.movies.isEmpty) {
      return const SliverToBoxAdapter(
        child: _ShimmerLoader(),
      );
    } else if (state.error.isNotEmpty && state.movies.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 50, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                state.error,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => notifier.loadTrendingMovies(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else {
      return SliverPadding(
        padding: EdgeInsets.only(
          top: 16,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            _buildMovieGrid(state, isPortrait),
            if (state.isLoadingMore)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                  ),
                ),
              ),
            if (state.hasReachedMax && state.movies.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'No more movies to load',
                    style: TextStyle(
                      color: Colors.amber.withOpacity(0.7),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    }
  }

  Widget _buildMovieGrid(MovieState state, bool isPortrait) {
    return AnimationLimiter(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isPortrait ? 2 : 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isPortrait ? 0.65 : 0.8,
        ),
        itemCount: state.movies.length,
        itemBuilder: (context, index) {
          final movie = state.movies[index];
          final heroTag = 'poster-${movie.imdbID}-${UniqueKey()}';
          final isBookmarked = state.bookmarkedMovies.contains(movie.imdbID);

          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 500),
            columnCount: isPortrait ? 2 : 4,
            child: ScaleAnimation(
              scale: 0.5,
              child: FadeInAnimation(
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 800),
                        pageBuilder: (_, __, ___) => MovieDetailPage(
                          imdbID: movie.imdbID,
                          heroTag: heroTag,
                        ),
                        transitionsBuilder: (_, animation, __, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: heroTag,
                            child: CachedNetworkImage(
                              imageUrl: movie.poster != 'N/A'
                                  ? movie.poster
                                  : 'https://via.placeholder.com/300x450?text=No+Poster',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[900],
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.amber),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[900],
                                child: const Icon(Icons.error, color: Colors.white),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie.title,
                                  style: GoogleFonts.roboto(
                                    color: Colors.white,
                                    fontSize: isPortrait ? 16 : 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    movie.year,
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isBookmarked)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.bookmark,
                                  color: Colors.amber,
                                  size: 20,
                                ),
                              ),
                            ),
                          if (state.displayMode == MovieDisplayMode.popular)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'POPULAR',
                                  style: GoogleFonts.roboto(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final bool showSearchBar;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final VoidCallback onClear;
  final Function(String) onSearch;

  _SearchBarDelegate({
    required this.showSearchBar,
    required this.searchController,
    required this.searchFocusNode,
    required this.onClear,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: Colors.black,
      padding: const EdgeInsets.only(top: 16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: showSearchBar
            ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: TextField(
              key: const ValueKey('search-field'),
              controller: searchController,
              focusNode: searchFocusNode,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.only(top: 8),
                hintText: 'Search movies...',
                hintStyle: const TextStyle(color: Colors.white54),
                border: InputBorder.none,
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close, color: Colors.amber),
                  onPressed: onClear,
                ),
              ),
              onSubmitted: onSearch,
            ),
          ),
        )
            : const SizedBox.shrink(),
      ),
    );
  }

  @override
  double get maxExtent => showSearchBar ? 66 : 0;

  @override
  double get minExtent => showSearchBar ? 66 : 0;

  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) {
    return showSearchBar != oldDelegate.showSearchBar ||
        searchController != oldDelegate.searchController;
  }
}

class _ShimmerLoader extends StatelessWidget {
  const _ShimmerLoader();

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    return Shimmer.fromColors(
      baseColor: Colors.grey[900]!,
      highlightColor: Colors.grey[800]!,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isPortrait ? 2 : 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isPortrait ? 0.65 : 0.8,
            ),
            itemCount: 6,
            itemBuilder: (_, __) => Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}