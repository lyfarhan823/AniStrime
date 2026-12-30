import 'dart:convert';
import 'package:anistrime/models/models.dart';
import 'package:anistrime/services/metadata_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('cleanDescription strips HTML tags and entities', () {
    final cleaned = MetadataService.cleanDescription(
      'Line 1<br><br><i>Solo &amp; Shadow</i> &quot;Hero&quot;',
    );
    expect(cleaned, 'Line 1\n\nSolo & Shadow "Hero"');
  });

  test('searchAniList parses GraphQL anime metadata properly', () async {
    final mockClient = MockClient((req) async {
      expect(req.url.toString(), 'https://graphql.anilist.co');
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'data': {
              'Page': {
                'media': [
                  {
                    'id': 151807,
                    'title': {
                      'english': 'Solo Leveling',
                      'romaji': 'Ore dake Level Up na Ken',
                      'native': '俺だけレベルアップな件',
                    },
                    'description': 'A weak hunter awakens.<br>Now he levels up.',
                    'format': 'TV',
                    'episodes': 12,
                    'duration': 24,
                    'averageScore': 84,
                    'genres': ['Action', 'Fantasy'],
                    'status': 'FINISHED',
                    'seasonYear': 2024,
                    'startDate': {'year': 2024},
                    'isAdult': false,
                    'coverImage': {
                      'extraLarge': 'https://example.com/anilist_cover.jpg',
                    },
                    'bannerImage': 'https://example.com/anilist_banner.jpg',
                    'studios': {
                      'nodes': [
                        {'name': 'A-1 Pictures'},
                      ],
                    },
                  },
                ],
              },
            },
          }),
        ),
        200,
        headers: const {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final results = await MetadataService.searchAniList(
      'Solo Leveling',
      client: mockClient,
    );
    expect(results, hasLength(1));
    final r = results.first;
    expect(r.title, 'Solo Leveling');
    expect(r.year, 2024);
    expect(r.rating, 8.4);
    expect(r.isMovie, isFalse);
    expect(r.studio, 'A-1 Pictures');
    expect(r.airingStatus, 'Completed');
    expect(r.description, 'A weak hunter awakens.\nNow he levels up.');
  });

  test('enrichWithTmdb pulls HD poster & backdrop before card creation', () async {
    final mockClient = MockClient((req) async {
      expect(req.url.host, 'api.themoviedb.org');
      expect(req.url.queryParameters['api_key'], 'test_key');
      return http.Response(
        jsonEncode({
          'results': [
            {
              'name': 'Solo Leveling',
              'first_air_date': '2024-01-07',
              'poster_path': '/tmdb_poster.jpg',
              'backdrop_path': '/tmdb_backdrop.jpg',
            },
          ],
        }),
        200,
      );
    });

    const raw = AnimeSearchResult(
      anilistId: 151807,
      title: 'Solo Leveling',
      description: 'Hunter levels up.',
      format: 'TV',
      isMovie: false,
      year: 2024,
      rating: 8.4,
      maturityRating: 'TV-14',
      genres: ['Action', 'Fantasy'],
      studio: 'A-1 Pictures',
      airingStatus: 'Completed',
      anilistCoverUrl: 'https://example.com/anilist_cover.jpg',
      anilistBannerUrl: 'https://example.com/anilist_banner.jpg',
    );

    final enriched = await MetadataService.enrichWithTmdb(
      raw,
      apiKey: 'test_key',
      client: mockClient,
    );

    expect(enriched.posterFromTmdb, isTrue);
    expect(enriched.bannerFromTmdb, isTrue);
    expect(
      enriched.resolvedPosterUrl,
      'https://image.tmdb.org/t/p/w780/tmdb_poster.jpg',
    );
    expect(
      enriched.resolvedBannerUrl,
      'https://image.tmdb.org/t/p/w1280/tmdb_backdrop.jpg',
    );

    final card = enriched.toAnimeItem(
      isPublished: true,
      mp4Url: 'https://example.com/ep1.mp4',
    );
    expect(card.type, AnimeType.series);
    expect(card.posterUrl, enriched.resolvedPosterUrl);
    expect(card.bannerUrl, enriched.resolvedBannerUrl);
    expect(card.episodes, hasLength(1));
    expect(card.isPublished, isTrue);
  });
}
