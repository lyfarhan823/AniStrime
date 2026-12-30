import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/anistrime_theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/netflix_cards.dart';
import 'anime_detail_screen.dart';
import 'video_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filterType = 'all'; // all, series, movies
  String? _selectedGenre;

  void _openDetail(AnimeItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AnimeDetailScreen(animeId: item.id)),
    );
  }

  void _playAnime(AnimeItem item, {Episode? episode}) {
    final targetEp =
        episode ?? (item.episodes.isNotEmpty ? item.episodes.first : null);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(anime: item, episode: targetEp),
      ),
    );
  }

  void _showGenrePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AniColors.surface.withValues(alpha: 0.96),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.65,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AniColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Categories',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(
                        title: Text(
                          'All Categories',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _selectedGenre == null
                                ? AniColors.red
                                : AniColors.textPrimary,
                            fontWeight: _selectedGenre == null
                                ? FontWeight.w800
                                : FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        onTap: () {
                          setState(() => _selectedGenre = null);
                          Navigator.pop(ctx);
                        },
                      ),
                      ...AniSeedData.allGenres.map(
                        (genre) => ListTile(
                          title: Text(
                            genre,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _selectedGenre == genre
                                  ? AniColors.red
                                  : AniColors.textPrimary,
                              fontWeight: _selectedGenre == genre
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          onTap: () {
                            setState(() => _selectedGenre = genre);
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // Apply top filter pills
    var filtered = state.publishedCatalog;
    if (_filterType == 'series') {
      filtered = filtered.where((a) => a.type == AnimeType.series).toList();
    } else if (_filterType == 'movies') {
      filtered = filtered.where((a) => a.type == AnimeType.movie).toList();
    }
    if (_selectedGenre != null) {
      filtered = filtered
          .where((a) => a.genres.contains(_selectedGenre))
          .toList();
    }

    final hero =
        (_filterType == 'all' && _selectedGenre == null
            ? state.featuredHero
            : null) ??
        (filtered.isNotEmpty ? filtered.first : null);
    final continueList = state.continueWatchingList;
    final top10 = state.top10List;
    final trending = state.trendingList;
    final movies = state.movieList;
    final actionList = filtered
        .where(
          (a) =>
              a.genres.contains('Action') ||
              a.genres.contains('Cyberpunk') ||
              a.genres.contains('Mecha'),
        )
        .toList();
    final fantasyList = filtered
        .where(
          (a) =>
              a.genres.contains('Fantasy') ||
              a.genres.contains('Romance') ||
              a.genres.contains('Supernatural'),
        )
        .toList();

    return Scaffold(
      backgroundColor: AniColors.bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Maintenance Banner
              if (state.settings.maintenanceMode && !state.canAccessAdminPanel)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.construction_rounded,
                            color: AniColors.gold,
                            size: 56,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'AniStrime Maintenance',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'We are upgrading our streaming servers. Please check back shortly!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AniColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                // Hero Billboard
                if (hero != null)
                  SliverToBoxAdapter(
                    child: _HeroBillboard(
                      item: hero,
                      inMyList: state.myListIds.contains(hero.id),
                      onPlay: () => _playAnime(hero),
                      onToggleMyList: () => state.toggleMyList(hero.id),
                      onInfo: () => _openDetail(hero),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 130)),

                // Owner Announcement Banner (optional)
                if (state.settings.announcementBanner.trim().isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AniColors.red.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AniColors.red.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.campaign_rounded,
                            color: AniColors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.settings.announcementBanner,
                              style: const TextStyle(
                                color: AniColors.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Continue Watching
                if (continueList.isNotEmpty && _selectedGenre == null)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Continue Watching',
                      height: 190,
                      children: continueList.map((prog) {
                        final item = state.publishedCatalog
                            .where((a) => a.id == prog.animeId)
                            .firstOrNull;
                        if (item == null) return const SizedBox.shrink();
                        final ep = item.episodes
                            .where((e) => e.id == prog.episodeId)
                            .firstOrNull;
                        return ContinueWatchingCard(
                          item: item,
                          progress: prog,
                          onPlay: () => _playAnime(item, episode: ep),
                          onInfo: () => _openDetail(item),
                        );
                      }).toList(),
                    ),
                  ),

                // Filtered results section if filter is active
                if (_filterType != 'all' || _selectedGenre != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedGenre != null
                                      ? '$_selectedGenre Anime'
                                      : _filterType == 'movies'
                                      ? 'Anime Movies'
                                      : 'Anime Series',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() {
                                  _filterType = 'all';
                                  _selectedGenre = null;
                                }),
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(color: AniColors.red),
                                ),
                              ),
                            ],
                          ),
                          if (filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 30),
                              child: Center(
                                child: Text(
                                  'No titles match this filter yet.',
                                  style: TextStyle(
                                    color: AniColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.64,
                                  ),
                              itemCount: filtered.length,
                              itemBuilder: (_, idx) => NetflixPosterCard(
                                item: filtered[idx],
                                onTap: () => _openDetail(filtered[idx]),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                // Trending Now
                if (trending.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Trending Now',
                      height: 178,
                      children: trending
                          .map(
                            (a) => NetflixPosterCard(
                              item: a,
                              onTap: () => _openDetail(a),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                // Top 10 Today
                if (top10.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Top 10 on AniStrime Today',
                      height: 168,
                      children: top10.asMap().entries.map((entry) {
                        return Top10AnimeCard(
                          rank: entry.value.top10Rank ?? (entry.key + 1),
                          item: entry.value,
                          onTap: () => _openDetail(entry.value),
                        );
                      }).toList(),
                    ),
                  ),

                // Anime Movies
                if (movies.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Blockbuster Anime Movies',
                      height: 178,
                      children: movies
                          .map(
                            (a) => NetflixPosterCard(
                              item: a,
                              onTap: () => _openDetail(a),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                // Action & Cyberpunk
                if (actionList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Action, Cyberpunk & Mecha',
                      height: 178,
                      children: actionList
                          .map(
                            (a) => NetflixPosterCard(
                              item: a,
                              onTap: () => _openDetail(a),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                // Fantasy & Romance
                if (fantasyList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _SectionRow(
                      title: 'Fantasy, Romance & Mystery',
                      height: 178,
                      children: fantasyList
                          .map(
                            (a) => NetflixPosterCard(
                              item: a,
                              onTap: () => _openDetail(a),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 36)),
              ],
            ],
          ),

          // Translucent Netflix Top Navigation Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                bottom: 10,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.85),
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AniBrandLogo(height: 28),
                      const Spacer(),
                      IconButton(
                        onPressed: () => state.setNavIndex(1),
                        icon: const Icon(Icons.search_rounded, size: 25),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => state.setNavIndex(4),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: state.isOwner
                                ? AniColors.gold
                                : state.canAccessAdminPanel
                                ? AniColors.red
                                : AniColors.cardHover,
                            border: Border.all(
                              color: Colors.white24,
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              state.currentUser?.displayName.isNotEmpty == true
                                  ? state.currentUser!.displayName[0]
                                        .toUpperCase()
                                  : 'A',
                              style: TextStyle(
                                color: state.isOwner
                                    ? Colors.black
                                    : Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _FilterPill(
                        label: 'Series',
                        active: _filterType == 'series',
                        onTap: () => setState(
                          () => _filterType =
                              _filterType == 'series' ? 'all' : 'series',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Movies',
                        active: _filterType == 'movies',
                        onTap: () => setState(
                          () => _filterType =
                              _filterType == 'movies' ? 'all' : 'movies',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: _selectedGenre ?? 'Categories',
                        active: _selectedGenre != null,
                        showArrow: true,
                        onTap: _showGenrePicker,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool showArrow;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    this.showArrow = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? Colors.white : Colors.white38,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (showArrow) ...[
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroBillboard extends StatelessWidget {
  final AnimeItem item;
  final bool inMyList;
  final VoidCallback onPlay;
  final VoidCallback onToggleMyList;
  final VoidCallback onInfo;

  const _HeroBillboard({
    required this.item,
    required this.inMyList,
    required this.onPlay,
    required this.onToggleMyList,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final heroH = (screenH * 0.60).clamp(430.0, 560.0);

    return SizedBox(
      height: heroH,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ArtworkImage(
            path: item.bannerUrl.isNotEmpty ? item.bannerUrl : item.posterUrl,
            fit: BoxFit.cover,
          ),
          // Dramatic Netflix bottom fade scrim
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.35, 0.72, 1.0],
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.transparent,
                  AniColors.bg.withValues(alpha: 0.78),
                  AniColors.bg,
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AniColors.red,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text(
                        'A',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.type == AnimeType.movie
                          ? 'ORIGINAL ANIME MOVIE'
                          : 'ORIGINAL ANIME SERIES',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    height: 1.05,
                    shadows: [
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${item.matchPercent}% Match',
                      style: const TextStyle(
                        color: AniColors.emerald,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '•  ${item.year}  •',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white54),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        item.maturityRating,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ...item.genres
                        .take(3)
                        .map(
                          (g) => Text(
                            '• $g',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // My List
                    Expanded(
                      child: GestureDetector(
                        onTap: onToggleMyList,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              inMyList
                                  ? Icons.check_rounded
                                  : Icons.add_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'My List',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Big White Play Button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: onPlay,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 28),
                        label: const Text(
                          'Play',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    // Info
                    Expanded(
                      child: GestureDetector(
                        onTap: onInfo,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Info',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  final String title;
  final double height;
  final List<Widget> children;

  const _SectionRow({
    required this.title,
    required this.height,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: const TextStyle(
                color: AniColors.textPrimary,
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: height,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: children.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) => children[idx],
            ),
          ),
        ],
      ),
    );
  }
}
