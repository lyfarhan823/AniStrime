import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/anistrime_theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/netflix_cards.dart';
import 'admin/anime_editor_screen.dart';
import 'video_player_screen.dart';

class AnimeDetailScreen extends StatefulWidget {
  final String animeId;

  const AnimeDetailScreen({super.key, required this.animeId});

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  int _selectedSeason = 1;
  int _tabIndex = 0; // 0 = Episodes/More, 1 = Related

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final item = state.allCatalog
        .where((a) => a.id == widget.animeId)
        .firstOrNull;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AniColors.bg),
        body: const Center(child: Text('Title not found or removed.')),
      );
    }

    final inMyList = state.myListIds.contains(item.id);
    final progress = state.progressFor(item.id);
    final seasons = item.seasons;
    if (!seasons.contains(_selectedSeason)) {
      _selectedSeason = seasons.first;
    }
    final seasonEpisodes =
        item.episodes.where((e) => e.seasonNumber == _selectedSeason).toList()
          ..sort((a, b) => a.episodeNumber.compareTo(b.episodeNumber));
    final related = state.publishedCatalog
        .where(
          (a) =>
              a.id != item.id &&
              a.genres.any((g) => item.genres.contains(g)),
        )
        .take(6)
        .toList();

    final resumeEpisode = progress != null && item.episodes.isNotEmpty
        ? item.episodes
                  .where((e) => e.id == progress.episodeId)
                  .firstOrNull ??
              item.episodes.first
        : (item.episodes.isNotEmpty ? item.episodes.first : null);

    void play({Episode? episode, int initialServer = 1}) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(
            anime: item,
            episode: episode,
            initialServerSlot: initialServer,
          ),
        ),
      );
    }

    final hasSecondary = item.type == AnimeType.movie
        ? item.movieSecondaryUrl.trim().isNotEmpty
        : (resumeEpisode?.secondaryUrl.trim().isNotEmpty ?? false);

    return Scaffold(
      backgroundColor: AniColors.bg,
      body: CustomScrollView(
        slivers: [
          // Banner App Bar
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AniColors.bg,
            actions: [
              if (state.canAccessAdminPanel)
                IconButton(
                  tooltip: 'Edit in Admin Panel',
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: AniColors.gold,
                      size: 18,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AnimeEditorScreen(existingItem: item),
                    ),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: () => play(episode: resumeEpisode),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ArtworkImage(
                      path: item.bannerUrl.isNotEmpty
                          ? item.bannerUrl
                          : item.posterUrl,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.35),
                            Colors.transparent,
                            AniColors.bg,
                          ],
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ),
                    if (!item.isPublished)
                      Positioned(
                        top: 90,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AniColors.gold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'DRAFT • ADMIN ONLY',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Metadata & Actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (item.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        color: AniColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${item.matchPercent}% Match',
                        style: const TextStyle(
                          color: AniColors.emerald,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${item.year}',
                        style: const TextStyle(color: AniColors.textSecondary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AniColors.card,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AniColors.border),
                        ),
                        child: Text(
                          item.maturityRating,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        item.type == AnimeType.movie
                            ? item.durationLabel
                            : '${item.seasons.length} Season${item.seasons.length > 1 ? "s" : ""} • ${item.episodes.length} Ep',
                        style: const TextStyle(color: AniColors.textSecondary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white38),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'HD',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Primary White Play / Resume Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => play(
                        episode: resumeEpisode,
                        initialServer: state.settings.defaultServerSlot,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: Text(
                        item.type == AnimeType.movie
                            ? (progress != null ? 'Resume Movie' : 'Play Movie')
                            : (progress != null && resumeEpisode != null
                                  ? 'Resume S${resumeEpisode.seasonNumber}:E${resumeEpisode.episodeNumber}'
                                  : 'Play Episode 1'),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                  // Secondary Streaming Link Quick Launch Button
                  if (state.settings.secondaryServerEnabled && hasSecondary) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => play(
                          episode: resumeEpisode,
                          initialServer: 2,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: AniColors.border),
                          backgroundColor: AniColors.card,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: const Icon(
                          Icons.swap_horiz_rounded,
                          color: AniColors.cyan,
                          size: 20,
                        ),
                        label: Text(
                          'Stream on ${item.type == AnimeType.movie ? item.movieSecondaryLabel : (resumeEpisode?.secondaryLabel ?? state.settings.secondaryServerLabel)}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Text(
                    item.description,
                    style: const TextStyle(
                      color: AniColors.textPrimary,
                      fontSize: 13.5,
                      height: 1.48,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Studio: ${item.studio}  •  Status: ${item.airingStatus}  •  ${NumberFormat.compact().format(item.views)} views',
                    style: const TextStyle(
                      color: AniColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.genres
                        .map(
                          (g) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AniColors.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AniColors.border),
                            ),
                            child: Text(
                              g,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AniColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 18),
                  // Action Icon Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ActionBtn(
                        icon: inMyList ? Icons.check_rounded : Icons.add_rounded,
                        label: inMyList ? 'Saved' : 'My List',
                        color: inMyList ? AniColors.emerald : Colors.white,
                        onTap: () => state.toggleMyList(item.id),
                      ),
                      _ActionBtn(
                        icon: Icons.star_rounded,
                        label: '${item.rating.toStringAsFixed(1)}/10',
                        color: AniColors.gold,
                        onTap: () {},
                      ),
                      _ActionBtn(
                        icon: Icons.hd_rounded,
                        label: 'MP4 + S2',
                        color: AniColors.cyan,
                        onTap: () => play(episode: resumeEpisode),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Netflix Tabs: Episodes / More Like This
                  Row(
                    children: [
                      if (item.type == AnimeType.series)
                        _TabButton(
                          label: 'EPISODES',
                          active: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                      if (item.type == AnimeType.series)
                        const SizedBox(width: 24),
                      _TabButton(
                        label: 'MORE LIKE THIS',
                        active:
                            item.type == AnimeType.movie || _tabIndex == 1,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Tab Content
          if (item.type == AnimeType.series && _tabIndex == 0) ...[
            if (seasons.length > 1)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AniColors.card,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AniColors.border),
                      ),
                      child: DropdownButton<int>(
                        value: _selectedSeason,
                        dropdownColor: AniColors.card,
                        items: seasons
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text('Season $s'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedSeason = v);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            if (seasonEpisodes.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No episodes added yet. Add episodes from the Admin Panel.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AniColors.textSecondary),
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((_, idx) {
                  final ep = seasonEpisodes[idx];
                  final isCurrent = progress?.episodeId == ep.id;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => play(episode: ep),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 132,
                                height: 76,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ArtworkImage(
                                      path: ep.thumbnailUrl.isNotEmpty
                                          ? ep.thumbnailUrl
                                          : item.bannerUrl,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    Center(
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.65,
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                    if (isCurrent)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 0,
                                        child: ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                bottom: Radius.circular(8),
                                              ),
                                          child: LinearProgressIndicator(
                                            value: progress!.fraction,
                                            minHeight: 3,
                                            color: AniColors.red,
                                            backgroundColor: Colors.white24,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${ep.episodeNumber}. ${ep.title}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '${ep.durationMinutes}m',
                                          style: const TextStyle(
                                            color: AniColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _sourceTag('MP4', AniColors.emerald),
                                        if (ep.secondaryUrl.trim().isNotEmpty) ...[
                                          const SizedBox(width: 4),
                                          _sourceTag('S2', AniColors.cyan),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (ep.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              ep.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AniColors.textSecondary,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }, childCount: seasonEpisodes.length),
              ),
          ] else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.64,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, idx) => NetflixPosterCard(
                    item: related[idx],
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) =>
                            AnimeDetailScreen(animeId: related[idx].id),
                      ),
                    ),
                  ),
                  childCount: related.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 36)),
        ],
      ),
    );
  }

  Widget _sourceTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AniColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 3.5,
            width: 58,
            color: active ? AniColors.red : Colors.transparent,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AniColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
