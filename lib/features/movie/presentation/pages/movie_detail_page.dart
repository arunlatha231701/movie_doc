import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:readmore/readmore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:moviedoc/features/movie/domain/entities/movie_detail_entity.dart';
import 'package:moviedoc/features/movie/presentation/providers/movie_provider.dart';
import 'package:share_plus/share_plus.dart';

class MovieDetailPage extends ConsumerStatefulWidget {
  final String imdbID;
  final String? heroTag;

  const MovieDetailPage({Key? key, required this.imdbID, this.heroTag})
      : super(key: key);

  @override
  ConsumerState<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends ConsumerState<MovieDetailPage> {
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(movieProvider.notifier).getMovieDetails(widget.imdbID);
    });
    _checkBookmarkStatus();
  }

  Future<void> _checkBookmarkStatus() async {
    final bookmarked = ref.read(movieProvider).bookmarkedMovies.contains(widget.imdbID);
    setState(() => _isBookmarked = bookmarked);
  }

  Future<void> _toggleBookmark() async {
    await ref.read(movieProvider.notifier).toggleBookmark(widget.imdbID);
    _checkBookmarkStatus();
  }

  Future<void> _launchWebsite(String url) async {
    if (url.isEmpty || url == 'N/A') return;

    try {
      if (await canLaunch(url)) {
        await launch(url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(movieProvider);
    final movieDetail = state.movieDetail;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight:
                isPortrait ? screenHeight * 0.45 : screenHeight * 0.3,
            floating: false,
            pinned: true,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                movieDetail?.title ?? '',
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: isPortrait ? 22 : 18,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (movieDetail?.poster != null)
                    Hero(
                      tag: widget.heroTag ?? 'poster-${widget.imdbID}',
                      child: Image.network(
                        movieDetail?.poster ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[900],
                          child: const Icon(Icons.error, color: Colors.white),
                        ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.amber),
                            ),
                          );
                        },
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.9),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.fullscreen, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  if (movieDetail != null) {
                    _shareMovie(movieDetail);
                  }
                },
              ),
            ],
          ),
          if (state.isLoadingDetail)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
            )
          else if (movieDetail != null)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildInfoRow(movieDetail, screenWidth),
                  const SizedBox(height: 20),
                  _buildGenreChips(movieDetail.genre),
                  const SizedBox(height: 25),
                  _buildPlotSection(movieDetail.plot),
                  const SizedBox(height: 30),
                  _buildDetailsGrid(movieDetail, isPortrait, screenWidth),
                  const SizedBox(height: 30),
                  if (movieDetail.website != 'N/A' &&
                      movieDetail.website.isNotEmpty)
                    _buildWebsiteButton(movieDetail.website),
                  const SizedBox(height: 40),
                ]),
              ),
            )
          else if (state.errorDetail.isNotEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 50, color: Colors.red),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        state.errorDetail,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => ref
                          .read(movieProvider.notifier)
                          .getMovieDetails(widget.imdbID),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        child: Icon(
          _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          color: Colors.black,
        ),
        onPressed: _toggleBookmark,
      ),
    );
  }

  Widget _buildInfoRow(MovieDetailEntity movieDetail, double screenWidth) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRatingChip(movieDetail.imdbRating),
            const SizedBox(width: 12),
            _buildInfoChip(Icons.schedule, movieDetail.runtime),
            const SizedBox(width: 12),
            _buildInfoChip(Icons.calendar_today, movieDetail.year),
            const SizedBox(width: 12),
            if (movieDetail.metascore != 'N/A')
              _buildMetascoreChip(movieDetail.metascore),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreChips(String genre) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: genre
              .split(',')
              .map((genre) => Chip(
                    label: Text(
                      genre.trim(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.amber.withOpacity(0.2),
                    side: BorderSide(color: Colors.amber.withOpacity(0.5)),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildPlotSection(String plot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SYNOPSIS',
          style: GoogleFonts.orbitron(
            color: Colors.amber,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        ReadMoreText(
          plot,
          trimLines: 4,
          trimMode: TrimMode.Line,
          trimCollapsedText: ' Read more',
          trimExpandedText: ' Show less',
          style: GoogleFonts.roboto(
            color: Colors.white,
            fontSize: 16,
            height: 1.5,
          ),
          moreStyle: const TextStyle(
            color: Colors.amber,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsGrid(
      MovieDetailEntity movieDetail, bool isPortrait, double screenWidth) {
    final crossAxisCount = isPortrait ? 2 : (screenWidth > 800 ? 4 : 3);
    final childAspectRatio = isPortrait
        ? (screenWidth > 400 ? 3.2 : 1.4)
        : (screenWidth > 800 ? 4 : 3.5);

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: childAspectRatio.toDouble(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildDetailTile('Director', movieDetail.director),
        _buildDetailTile('Writer', movieDetail.writer),
        _buildDetailTile('Cast', movieDetail.actors),
        _buildDetailTile('Language', movieDetail.language),
        _buildDetailTile('Country', movieDetail.country),
        _buildDetailTile('Awards', movieDetail.awards),
        _buildDetailTile('Box Office', movieDetail.boxOffice),
        _buildDetailTile('Production', movieDetail.production),
      ],
    );
  }

  Widget _buildWebsiteButton(String website) {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.language, color: Colors.black),
        label: Text(
          'Official Website',
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: () => _launchWebsite(website),
      ),
    );
  }

  Widget _buildRatingChip(String rating) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 80),
      child: Chip(
        avatar: const Icon(Icons.star, color: Colors.amber),
        label: Text(
          '$rating/10',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        side: BorderSide(color: Colors.amber.withOpacity(0.5)),
      ),
    );
  }

  Widget _buildMetascoreChip(String metascore) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 80),
      child: Chip(
        avatar: const Icon(Icons.star_half, color: Colors.green),
        label: Text(
          metascore,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        side: const BorderSide(color: Colors.green),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 80),
      child: Chip(
        avatar: Icon(icon, size: 18, color: Colors.amber),
        label: Text(
          text,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        side: BorderSide(color: Colors.amber.withOpacity(0.5)),
      ),
    );
  }

  Widget _buildDetailTile(String label, String value) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.amber.withOpacity(0.3)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.roboto(
                  color: Colors.amber,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth,
                  minHeight: 20,
                  maxHeight: constraints.maxHeight * 0.5, // Limit expansion
                ),
                child: ReadMoreText(
                  value,
                  trimLines: 1,
                  trimMode: TrimMode.Line,
                  trimCollapsedText: ' More',
                  trimExpandedText: ' Less',
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  moreStyle: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                  lessStyle: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareMovie(MovieDetailEntity movieDetail) {
    final shareText =
        'Check out "${movieDetail.title}" (${movieDetail.year}) - ${movieDetail.imdbRating}/10\n\n'
        '${movieDetail.plot}\n\n'
        'Director: ${movieDetail.director}\n'
        'Stars: ${movieDetail.actors}';

    Share.share(shareText);
  }
}
