import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class TmdbArtwork {
  final String title;
  final String? year;
  final String mediaType; // tv or movie
  final String posterUrl;
  final String backdropUrl;

  const TmdbArtwork({
    required this.title,
    this.year,
    required this.mediaType,
    this.posterUrl = '',
    this.backdropUrl = '',
  });
}

class AnimeSearchResult {
  final int anilistId;
  final String title;
  final String romajiTitle;
  final String nativeTitle;
  final String description;
  final String format; // TV, MOVIE, OVA, ONA, SPECIAL
  final bool isMovie;
  final int? episodeCount;
  final int? durationMinutes;
  final int year;
  final double rating;
  final String maturityRating;
  final List<String> genres;
  final String studio;
  final String airingStatus;
  final String anilistCoverUrl;
  final String anilistBannerUrl;
  final String tmdbPosterUrl;
  final String tmdbBackdropUrl;
  final bool posterFromTmdb;
  final bool bannerFromTmdb;

  const AnimeSearchResult({
    required this.anilistId,
    required this.title,
    this.romajiTitle = '',
    this.nativeTitle = '',
    required this.description,
    required this.format,
    required this.isMovie,
    this.episodeCount,
    this.durationMinutes,
    required this.year,
    required this.rating,
    required this.maturityRating,
    required this.genres,
    required this.studio,
    required this.airingStatus,
    this.anilistCoverUrl = '',
    this.anilistBannerUrl = '',
    this.tmdbPosterUrl = '',
    this.tmdbBackdropUrl = '',
    this.posterFromTmdb = false,
    this.bannerFromTmdb = false,
  });

  String get resolvedPosterUrl =>
      tmdbPosterUrl.isNotEmpty ? tmdbPosterUrl : anilistCoverUrl;

  String get resolvedBannerUrl => tmdbBackdropUrl.isNotEmpty
      ? tmdbBackdropUrl
      : (anilistBannerUrl.isNotEmpty ? anilistBannerUrl : resolvedPosterUrl);

  String get subtitle {
    final parts = <String>[];
    if (nativeTitle.isNotEmpty) {
      parts.add(nativeTitle);
    } else if (romajiTitle.isNotEmpty && romajiTitle != title) {
      parts.add(romajiTitle);
    }
    parts.add(isMovie ? 'Movie' : format);
    return parts.join(' • ');
  }

  String get durationLabel {
    final mins = durationMinutes ?? (isMovie ? 105 : 24);
    if (isMovie && mins >= 60) {
      final h = mins ~/ 60;
      final m = mins % 60;
      return '${h}h ${m}m';
    }
    return '${mins}m/ep';
  }

  AnimeSearchResult copyWith({
    String? tmdbPosterUrl,
    String? tmdbBackdropUrl,
    bool? posterFromTmdb,
    bool? bannerFromTmdb,
  }) {
    return AnimeSearchResult(
      anilistId: anilistId,
      title: title,
      romajiTitle: romajiTitle,
      nativeTitle: nativeTitle,
      description: description,
      format: format,
      isMovie: isMovie,
      episodeCount: episodeCount,
      durationMinutes: durationMinutes,
      year: year,
      rating: rating,
      maturityRating: maturityRating,
      genres: genres,
      studio: studio,
      airingStatus: airingStatus,
      anilistCoverUrl: anilistCoverUrl,
      anilistBannerUrl: anilistBannerUrl,
      tmdbPosterUrl: tmdbPosterUrl ?? this.tmdbPosterUrl,
      tmdbBackdropUrl: tmdbBackdropUrl ?? this.tmdbBackdropUrl,
      posterFromTmdb: posterFromTmdb ?? this.posterFromTmdb,
      bannerFromTmdb: bannerFromTmdb ?? this.bannerFromTmdb,
    );
  }

  AnimeItem toAnimeItem({
    bool isPublished = false,
    bool isFeaturedHero = false,
    bool isTrending = false,
    int? top10Rank,
    String mp4Url = '',
    String secondaryUrl = '',
    String secondaryLabel = 'Server 2 (Backup)',
    StreamSourceType secondaryType = StreamSourceType.auto,
  }) {
    final now = DateTime.now();
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final id = 'al-$anilistId-${slug.isEmpty ? "anime" : slug}';

    return AnimeItem(
      id: id,
      title: title,
      subtitle: subtitle,
      description: description,
      type: isMovie ? AnimeType.movie : AnimeType.series,
      posterUrl: resolvedPosterUrl,
      bannerUrl: resolvedBannerUrl,
      year: year,
      rating: rating,
      maturityRating: maturityRating,
      durationLabel: durationLabel,
      studio: studio,
      airingStatus: airingStatus,
      genres: genres.isEmpty ? const ['Action'] : genres,
      isPublished: isPublished,
      isFeaturedHero: isFeaturedHero,
      isTrending: isTrending,
      top10Rank: top10Rank,
      movieMp4Url: isMovie ? mp4Url.trim() : '',
      movieSecondaryUrl: isMovie ? secondaryUrl.trim() : '',
      movieSecondaryLabel: secondaryLabel,
      movieSecondaryType: secondaryType,
      episodes: (!isMovie && mp4Url.trim().isNotEmpty)
          ? [
              Episode(
                id: '${id}_s1e1',
                seasonNumber: 1,
                episodeNumber: 1,
                title: 'Episode 1',
                description: description,
                durationMinutes: durationMinutes ?? 24,
                thumbnailUrl: resolvedBannerUrl,
                mp4Url: mp4Url.trim(),
                secondaryUrl: secondaryUrl.trim(),
                secondaryLabel: secondaryLabel,
                secondaryType: secondaryType,
              ),
            ]
          : const [],
      createdAt: now,
      updatedAt: now,
    );
  }
}

class MetadataService {
  static const String _anilistEndpoint = 'https://graphql.anilist.co';
  static const String _tmdbBase = 'https://api.themoviedb.org/3';
  static const String _tmdbPosterPrefix = 'https://image.tmdb.org/t/p/w780';
  static const String _tmdbBackdropPrefix = 'https://image.tmdb.org/t/p/w1280';

  static const String _anilistQuery = r'''
query ($search: String, $perPage: Int) {
  Page(page: 1, perPage: $perPage) {
    media(search: $search, type: ANIME, sort: [SEARCH_MATCH, POPULARITY_DESC]) {
      id
      title {
        english
        romaji
        native
      }
      description(asHtml: false)
      format
      episodes
      duration
      averageScore
      genres
      status
      seasonYear
      startDate {
        year
      }
      isAdult
      coverImage {
        extraLarge
        large
      }
      bannerImage
      studios(isMain: true) {
        nodes {
          name
        }
      }
    }
  }
}
''';

  static String cleanDescription(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    return raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static String mapAiringStatus(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'RELEASING':
        return 'Ongoing';
      case 'NOT_YET_RELEASED':
        return 'Upcoming';
      case 'FINISHED':
      case 'CANCELLED':
      default:
        return 'Completed';
    }
  }

  static String inferMaturity(bool isAdult, List<String> genres) {
    if (isAdult) return '18+';
    if (genres.any(
      (g) =>
          g.toLowerCase() == 'horror' ||
          g.toLowerCase() == 'psychological' ||
          g.toLowerCase() == 'thriller',
    )) {
      return 'TV-MA';
    }
    return 'TV-14';
  }

  /// Searches AniList GraphQL API by anime series or movie name.
  static Future<List<AnimeSearchResult>> searchAniList(
    String query, {
    int perPage = 12,
    http.Client? client,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final resp = await httpClient
          .post(
            Uri.parse(_anilistEndpoint),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'query': _anilistQuery,
              'variables': {'search': trimmed, 'perPage': perPage},
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (resp.statusCode != 200) {
        throw Exception('AniList API error (${resp.statusCode})');
      }

      final body = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final page = (body['data'] as Map<String, dynamic>?)?['Page']
          as Map<String, dynamic>?;
      final mediaList = (page?['media'] as List?) ?? [];

      return mediaList.map((raw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final titleMap = Map<String, dynamic>.from(
          (m['title'] as Map?) ?? const {},
        );
        final english = (titleMap['english'] as String?)?.trim() ?? '';
        final romaji = (titleMap['romaji'] as String?)?.trim() ?? '';
        final native = (titleMap['native'] as String?)?.trim() ?? '';
        final displayTitle = english.isNotEmpty
            ? english
            : (romaji.isNotEmpty ? romaji : native);

        final format = (m['format'] as String?) ?? 'TV';
        final isMovie = format.toUpperCase() == 'MOVIE';
        final startDate = Map<String, dynamic>.from(
          (m['startDate'] as Map?) ?? const {},
        );
        final year =
            (m['seasonYear'] as num?)?.toInt() ??
            (startDate['year'] as num?)?.toInt() ??
            DateTime.now().year;
        final avgScore = (m['averageScore'] as num?)?.toDouble() ?? 80.0;
        final rating = (avgScore / 10.0).clamp(1.0, 10.0);
        final genres =
            (m['genres'] as List?)?.map((g) => g.toString()).toList() ?? [];
        final studiosNode =
            ((m['studios'] as Map?)?['nodes'] as List?) ?? const [];
        final studioName = studiosNode.isNotEmpty
            ? ((studiosNode.first as Map)['name'] as String?) ??
                  'AniStrime Studios'
            : 'AniStrime Studios';
        final coverMap = Map<String, dynamic>.from(
          (m['coverImage'] as Map?) ?? const {},
        );
        final coverUrl =
            (coverMap['extraLarge'] as String?) ??
            (coverMap['large'] as String?) ??
            '';
        final bannerUrl = (m['bannerImage'] as String?) ?? '';
        final isAdult = m['isAdult'] as bool? ?? false;

        return AnimeSearchResult(
          anilistId: (m['id'] as num).toInt(),
          title: displayTitle,
          romajiTitle: romaji,
          nativeTitle: native,
          description: cleanDescription(m['description'] as String?),
          format: format,
          isMovie: isMovie,
          episodeCount: (m['episodes'] as num?)?.toInt(),
          durationMinutes: (m['duration'] as num?)?.toInt(),
          year: year,
          rating: double.parse(rating.toStringAsFixed(1)),
          maturityRating: inferMaturity(isAdult, genres),
          genres: genres,
          studio: studioName,
          airingStatus: mapAiringStatus(m['status'] as String?),
          anilistCoverUrl: coverUrl,
          anilistBannerUrl: bannerUrl,
        );
      }).toList();
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Searches TMDB for high-resolution posters (2:3) and backdrops (16:9).
  static Future<List<TmdbArtwork>> fetchTmdbArtworkList(
    String query, {
    required String apiKey,
    bool? preferMovie,
    http.Client? client,
  }) async {
    final trimmed = query.trim();
    final key = apiKey.trim();
    if (trimmed.isEmpty || key.isEmpty) return [];

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final path = preferMovie == true
          ? 'search/movie'
          : preferMovie == false
          ? 'search/tv'
          : 'search/multi';

      final uri = Uri.parse('$_tmdbBase/$path').replace(
        queryParameters: {
          'api_key': key,
          'query': trimmed,
          'include_adult': 'false',
        },
      );

      final resp = await httpClient
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        return [];
      }

      final body = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final results = (body['results'] as List?) ?? [];
      final mapped = <TmdbArtwork>[];

      for (final raw in results) {
        final r = Map<String, dynamic>.from(raw as Map);
        final mediaType =
            (r['media_type'] as String?) ??
            (preferMovie == true ? 'movie' : 'tv');
        if (mediaType != 'tv' && mediaType != 'movie') continue;

        final posterPath = (r['poster_path'] as String?) ?? '';
        final backdropPath = (r['backdrop_path'] as String?) ?? '';
        if (posterPath.isEmpty && backdropPath.isEmpty) continue;

        final date =
            (r['release_date'] as String?) ??
            (r['first_air_date'] as String?) ??
            '';
        final year = date.length >= 4 ? date.substring(0, 4) : null;

        mapped.add(
          TmdbArtwork(
            title:
                ((r['name'] as String?) ?? (r['title'] as String?) ?? trimmed)
                    .trim(),
            year: year,
            mediaType: mediaType,
            posterUrl: posterPath.isNotEmpty
                ? '$_tmdbPosterPrefix$posterPath'
                : '',
            backdropUrl: backdropPath.isNotEmpty
                ? '$_tmdbBackdropPrefix$backdropPath'
                : '',
          ),
        );
      }

      return mapped;
    } catch (_) {
      return [];
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Automatically enriches an AniList result with TMDB HD Poster + Backdrop
  /// BEFORE the anime card is saved. Falls back gracefully to AniList artwork.
  static Future<AnimeSearchResult> enrichWithTmdb(
    AnimeSearchResult item, {
    required String apiKey,
    http.Client? client,
  }) async {
    if (apiKey.trim().isEmpty) return item;

    final candidates = <String>{
      item.title.trim(),
      if (item.romajiTitle.trim().isNotEmpty) item.romajiTitle.trim(),
    }.where((q) => q.isNotEmpty).toList();

    TmdbArtwork? best;
    for (final q in candidates) {
      var list = await fetchTmdbArtworkList(
        q,
        apiKey: apiKey,
        preferMovie: item.isMovie,
        client: client,
      );
      if (list.isEmpty) {
        list = await fetchTmdbArtworkList(
          q,
          apiKey: apiKey,
          preferMovie: null,
          client: client,
        );
      }
      if (list.isNotEmpty) {
        best = list.firstWhere(
          (a) =>
              a.year == '${item.year}' &&
              a.posterUrl.isNotEmpty,
          orElse: () => list.firstWhere(
            (a) => a.posterUrl.isNotEmpty,
            orElse: () => list.first,
          ),
        );
        break;
      }
    }

    if (best == null) return item;
    return item.copyWith(
      tmdbPosterUrl: best.posterUrl.isNotEmpty ? best.posterUrl : '',
      tmdbBackdropUrl: best.backdropUrl.isNotEmpty ? best.backdropUrl : '',
      posterFromTmdb: best.posterUrl.isNotEmpty,
      bannerFromTmdb: best.backdropUrl.isNotEmpty,
    );
  }
}
