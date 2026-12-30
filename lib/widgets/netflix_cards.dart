import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/anistrime_theme.dart';
import 'artwork_image.dart';

class AniBrandLogo extends StatelessWidget {
  final double height;
  final bool showWordmark;

  const AniBrandLogo({super.key, this.height = 28, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(height * 0.24),
          child: Image.asset(
            'assets/images/app_icon.png',
            width: height,
            height: height,
            fit: BoxFit.cover,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'ANI',
                  style: TextStyle(
                    color: AniColors.red,
                    fontSize: height * 0.72,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                ),
                TextSpan(
                  text: 'STRIME',
                  style: TextStyle(
                    color: AniColors.textPrimary,
                    fontSize: height * 0.72,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class NetflixPosterCard extends StatelessWidget {
  final AnimeItem item;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool showTitleBelow;

  const NetflixPosterCard({
    super.key,
    required this.item,
    required this.onTap,
    this.width = 118,
    this.height = 172,
    this.showTitleBelow = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ArtworkImage(
                    path: item.posterUrl,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                // Top-left mini AniStrime badge
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AniColors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.type == AnimeType.movie ? 'MOVIE' : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                // Top-right Top 10 indicator
                if (item.top10Rank != null && item.top10Rank! <= 10)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AniColors.red.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Text(
                        '#${item.top10Rank}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                // Bottom gradient + title overlay
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(7, 22, 7, 7),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(8),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (showTitleBelow) ...[
              const SizedBox(height: 6),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AniColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${item.year} • ${item.type == AnimeType.movie ? "Movie" : "${item.episodes.length} eps"}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AniColors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Top10AnimeCard extends StatelessWidget {
  final int rank;
  final AnimeItem item;
  final VoidCallback onTap;

  const Top10AnimeCard({
    super.key,
    required this.rank,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: rank >= 10 ? 168 : 148,
        height: 162,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Giant outlined rank number
            Positioned(
              left: 0,
              bottom: -6,
              child: Stack(
                children: [
                  Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 116,
                      fontWeight: FontWeight.w900,
                      height: 0.9,
                      letterSpacing: -6,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 3.2
                        ..color = const Color(0xFFB5B5C0),
                    ),
                  ),
                  Text(
                    '$rank',
                    style: const TextStyle(
                      fontSize: 116,
                      fontWeight: FontWeight.w900,
                      height: 0.9,
                      letterSpacing: -6,
                      color: AniColors.bg,
                    ),
                  ),
                ],
              ),
            ),
            // Poster card overlapping number
            Positioned(
              right: 0,
              top: 4,
              child: SizedBox(
                width: 106,
                height: 152,
                child: ArtworkImage(
                  path: item.posterUrl,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContinueWatchingCard extends StatelessWidget {
  final AnimeItem item;
  final WatchProgress progress;
  final VoidCallback onPlay;
  final VoidCallback onInfo;

  const ContinueWatchingCard({
    super.key,
    required this.item,
    required this.progress,
    required this.onPlay,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final ep = item.episodes
        .where((e) => e.id == progress.episodeId)
        .firstOrNull;
    return Container(
      width: 132,
      decoration: BoxDecoration(
        color: AniColors.card,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: onPlay,
            child: SizedBox(
              height: 148,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArtworkImage(path: item.posterUrl),
                  Container(color: Colors.black.withValues(alpha: 0.25)),
                  Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          LinearProgressIndicator(
            value: progress.fraction > 0 ? progress.fraction : 0.08,
            minHeight: 3,
            backgroundColor: Colors.white24,
            color: AniColors.red,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ep != null
                        ? 'S${ep.seasonNumber}:E${ep.episodeNumber}'
                        : item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AniColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onInfo,
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: AniColors.textSecondary,
                    size: 18,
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
