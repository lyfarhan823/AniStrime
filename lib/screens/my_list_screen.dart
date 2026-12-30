import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/anistrime_theme.dart';
import '../widgets/netflix_cards.dart';
import 'anime_detail_screen.dart';

class MyListScreen extends StatefulWidget {
  const MyListScreen({super.key});

  @override
  State<MyListScreen> createState() => _MyListScreenState();
}

class _MyListScreenState extends State<MyListScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    var items = state.myListItems;
    if (_filter == 'series') {
      items = items.where((a) => a.type == AnimeType.series).toList();
    } else if (_filter == 'movies') {
      items = items.where((a) => a.type == AnimeType.movie).toList();
    }

    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        title: const Text('My List'),
        backgroundColor: AniColors.bg,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                _chip('All', 'all'),
                const SizedBox(width: 8),
                _chip('Series', 'series'),
                const SizedBox(width: 8),
                _chip('Movies', 'movies'),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AniColors.card,
                              shape: BoxShape.circle,
                              border: Border.all(color: AniColors.border),
                            ),
                            child: const Icon(
                              Icons.bookmark_add_outlined,
                              color: AniColors.textSecondary,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Your list is empty',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap "+ My List" on any anime or movie to save it here for quick streaming.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AniColors.textSecondary),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: () => state.setNavIndex(0),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AniColors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Browse Anime'),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.56,
                        ),
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      return Stack(
                        children: [
                          NetflixPosterCard(
                            item: item,
                            showTitleBelow: true,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AnimeDetailScreen(animeId: item.id),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => state.toggleMyList(item.id),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String key) {
    final active = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => setState(() => _filter = key),
      selectedColor: Colors.white,
      backgroundColor: AniColors.card,
      labelStyle: TextStyle(
        color: active ? Colors.black : AniColors.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    );
  }
}
