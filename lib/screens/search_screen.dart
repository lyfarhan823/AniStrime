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

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _selectedGenre;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openDetail(AnimeItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AnimeDetailScreen(animeId: item.id)),
    );
  }

  void _play(AnimeItem item) {
    final ep = item.episodes.isNotEmpty ? item.episodes.first : null;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(anime: item, episode: ep),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.publishedCatalog;
    final q = _query.trim().toLowerCase();

    final results = all.where((item) {
      if (_selectedGenre != null && !item.genres.contains(_selectedGenre)) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.studio.toLowerCase().contains(q) ||
          item.year.toString().contains(q) ||
          item.genres.any((g) => g.toLowerCase().contains(q));
    }).toList();

    final showGrid = q.isNotEmpty || _selectedGenre != null;

    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: AniColors.bg,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search anime, movies, studios, genres...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AniColors.textSecondary,
                ),
                suffixIcon: q.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Quick genre chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: AniSeedData.allGenres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final genre = AniSeedData.allGenres[idx];
                final selected = _selectedGenre == genre;
                return ChoiceChip(
                  label: Text(genre),
                  selected: selected,
                  onSelected: (_) => setState(
                    () => _selectedGenre = selected ? null : genre,
                  ),
                  selectedColor: AniColors.red,
                  backgroundColor: AniColors.card,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AniColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: selected ? AniColors.red : AniColors.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: showGrid
                ? results.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: AniColors.textMuted,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'No anime found',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Try another title or genre.',
                                style: TextStyle(
                                  color: AniColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                          itemCount: results.length,
                          itemBuilder: (_, idx) => NetflixPosterCard(
                            item: results[idx],
                            onTap: () => _openDetail(results[idx]),
                          ),
                        )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Top Searches',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      ...all.map(
                        (item) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AniColors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _openDetail(item),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 120,
                                  height: 70,
                                  child: ArtworkImage(
                                    path: item.bannerUrl.isNotEmpty
                                        ? item.bannerUrl
                                        : item.posterUrl,
                                    borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${item.year} • ${item.type == AnimeType.movie ? "Movie" : "${item.episodes.length} eps"} • ${item.genres.take(2).join(", ")}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AniColors.textSecondary,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _play(item),
                                  icon: const Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
