import '../models/models.dart';

class AniSeedData {
  static const String ownerEmail = 'kf5961000@gmail.com';
  static const String packageName = 'com.anistrime.app';
  static const String releaseSha1 =
      'D8:8E:98:6B:75:7B:AC:E5:0F:BE:2F:BF:F8:66:46:54:5A:C1:10:8C';
  static const String releaseSha256 =
      'B1:5F:6C:09:63:07:DD:59:7F:C1:78:96:B3:63:EB:A4:B2:65:01:B5:4C:80:93:14:57:C5:A3:1C:B2:1F:3C:9D';

  // Publicly accessible open-license MP4 streams for immediate playback testing.
  static const String mp4Sintel =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4';
  static const String mp4Tears =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4';
  static const String mp4BigBuck =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
  static const String mp4Elephants =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4';
  static const String mp4Subaru =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4';
  static const String mp4Joyrides =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4';

  static const List<String> allGenres = [
    'Action',
    'Adventure',
    'Cyberpunk',
    'Drama',
    'Fantasy',
    'Mecha',
    'Mystery',
    'Romance',
    'Sci-Fi',
    'Shonen',
    'Slice of Life',
    'Supernatural',
  ];

  static const Map<String, String> bundledPosters = {
    'Shadow Blade': 'assets/images/poster_shadow_blade.jpg',
    'Neon Ronin': 'assets/images/poster_neon_ronin.jpg',
    'Starlight Mage': 'assets/images/poster_starlight_mage.jpg',
    'Crimson Mecha': 'assets/images/poster_crimson_mecha.jpg',
    'Sakura Promise': 'assets/images/poster_sakura_promise.jpg',
    'Abyss Blade': 'assets/images/poster_abyss_blade.jpg',
    'Eclipse Titan': 'assets/images/poster_eclipse_titan.jpg',
    'Void Oracle': 'assets/images/poster_void_oracle.jpg',
    'Sunset Echo': 'assets/images/poster_sunset_echo.jpg',
  };

  static const Map<String, String> bundledBanners = {
    'Shadow Blade (Hero)': 'assets/images/hero_shadow_blade.jpg',
    'Neon Ronin': 'assets/images/banner_neon_ronin.jpg',
    'Starlight Mage': 'assets/images/banner_starlight_mage.jpg',
    'Crimson Mecha': 'assets/images/banner_crimson_mecha.jpg',
    'Sakura Promise': 'assets/images/banner_sakura_promise.jpg',
  };

  static List<AnimeItem> initialCatalog() {
    final now = DateTime.now();
    return [
      AnimeItem(
        id: 'shadow-blade-zero',
        title: 'Shadow Blade Zero',
        subtitle: '影刃ゼロ • Original Series',
        description:
            'In a rain-drenched cyber-shogunate ruled by syndicate shrines, an exiled silver-haired ronin wields a forbidden crimson katana to sever the storm god\'s curse and reclaim his forgotten brother.',
        type: AnimeType.series,
        posterUrl: 'assets/images/poster_shadow_blade.jpg',
        bannerUrl: 'assets/images/hero_shadow_blade.jpg',
        year: 2026,
        rating: 9.6,
        maturityRating: 'TV-MA',
        durationLabel: '24m/ep',
        studio: 'Kurogane Works',
        airingStatus: 'Ongoing',
        genres: ['Action', 'Cyberpunk', 'Supernatural', 'Shonen'],
        isPublished: true,
        isFeaturedHero: true,
        isTrending: true,
        top10Rank: 1,
        views: 18420,
        saves: 4120,
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        episodes: [
          const Episode(
            id: 'sbz-s1-e1',
            seasonNumber: 1,
            episodeNumber: 1,
            title: 'Crimson Thunder Over Kyoto',
            description:
                'Ren awakens on the temple rooftop as neon lightning splits the sky and the Syndicate sends its first executioner.',
            durationMinutes: 24,
            thumbnailUrl: 'assets/images/hero_shadow_blade.jpg',
            mp4Url: mp4Tears,
            secondaryUrl: mp4Sintel,
            secondaryLabel: 'Server 2 (HD Mirror)',
            secondaryType: StreamSourceType.mp4,
            views: 6910,
          ),
          const Episode(
            id: 'sbz-s1-e2',
            seasonNumber: 1,
            episodeNumber: 2,
            title: 'Vow of the Broken Lantern',
            description:
                'A secret underground blacksmith offers to reforge the cursed blade—at the cost of a living memory.',
            durationMinutes: 23,
            thumbnailUrl: 'assets/images/banner_neon_ronin.jpg',
            mp4Url: mp4Sintel,
            secondaryUrl: mp4BigBuck,
            secondaryLabel: 'Server 2 (Backup)',
            secondaryType: StreamSourceType.mp4,
            views: 5830,
          ),
          const Episode(
            id: 'sbz-s1-e3',
            seasonNumber: 1,
            episodeNumber: 3,
            title: 'Neon Ghosts in Sector 9',
            description:
                'Cornered inside the floating shrine district, Ren unleashes the first seal of the Shadow Blade.',
            durationMinutes: 25,
            thumbnailUrl: 'assets/images/hero_shadow_blade.jpg',
            mp4Url: mp4BigBuck,
            secondaryUrl: '',
            secondaryLabel: 'Server 2',
            secondaryType: StreamSourceType.auto,
            views: 5680,
          ),
        ],
      ),
      AnimeItem(
        id: 'neon-ronin-2099',
        title: 'Neon Ronin 2099',
        subtitle: 'ネオン浪人 • Season 1',
        description:
            'A lone cyber-armored samurai patrols Tokyo\'s rain-slicked back alleys, hunting rogue AI warlords while chasing the last pure memory of his vanished clan.',
        type: AnimeType.series,
        posterUrl: 'assets/images/poster_neon_ronin.jpg',
        bannerUrl: 'assets/images/banner_neon_ronin.jpg',
        year: 2026,
        rating: 9.2,
        maturityRating: 'TV-14',
        durationLabel: '24m/ep',
        studio: 'Studio Mirage',
        airingStatus: 'Ongoing',
        genres: ['Cyberpunk', 'Action', 'Sci-Fi'],
        isPublished: true,
        isFeaturedHero: false,
        isTrending: true,
        top10Rank: 2,
        views: 15110,
        saves: 3290,
        createdAt: now.subtract(const Duration(days: 22)),
        updatedAt: now.subtract(const Duration(hours: 8)),
        episodes: const [
          Episode(
            id: 'nr-s1-e1',
            seasonNumber: 1,
            episodeNumber: 1,
            title: 'Rain on Circuit Street',
            description:
                'An encrypted distress call leads Kuro into an ambush hidden beneath a neon vending arcade.',
            durationMinutes: 24,
            thumbnailUrl: 'assets/images/banner_neon_ronin.jpg',
            mp4Url: mp4Elephants,
            secondaryUrl: mp4Tears,
            secondaryLabel: 'Server 2 (Backup)',
            secondaryType: StreamSourceType.mp4,
            views: 8110,
          ),
          Episode(
            id: 'nr-s1-e2',
            seasonNumber: 1,
            episodeNumber: 2,
            title: 'Steel Heart Protocol',
            description:
                'When his visor locks onto a familiar silhouette, Kuro must choose between his code and the truth.',
            durationMinutes: 24,
            thumbnailUrl: 'assets/images/banner_crimson_mecha.jpg',
            mp4Url: mp4Subaru,
            secondaryUrl: mp4Sintel,
            secondaryLabel: 'Server 2',
            secondaryType: StreamSourceType.mp4,
            views: 7000,
          ),
        ],
      ),
      AnimeItem(
        id: 'starlight-grimoire',
        title: 'Starlight Grimoire',
        subtitle: '星光の魔導書 • Complete',
        description:
            'Chosen by the thirteenth constellation, an apprentice mage rises above the mist-covered kingdom to rewrite a falling sky before the eclipse erases magic forever.',
        type: AnimeType.series,
        posterUrl: 'assets/images/poster_starlight_mage.jpg',
        bannerUrl: 'assets/images/banner_starlight_mage.jpg',
        year: 2025,
        rating: 9.4,
        maturityRating: 'PG-13',
        durationLabel: '24m/ep',
        studio: 'Aether Animation',
        airingStatus: 'Completed',
        genres: ['Fantasy', 'Adventure', 'Mystery'],
        isPublished: true,
        isFeaturedHero: false,
        isTrending: true,
        top10Rank: 3,
        views: 13840,
        saves: 3740,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 2)),
        episodes: const [
          Episode(
            id: 'sg-s1-e1',
            seasonNumber: 1,
            episodeNumber: 1,
            title: 'The Thirteenth Star',
            description:
                'A fallen starlight sigil awakens beneath the academy bridge and lifts Mira above the clouds.',
            durationMinutes: 26,
            thumbnailUrl: 'assets/images/banner_starlight_mage.jpg',
            mp4Url: mp4Sintel,
            secondaryUrl: mp4BigBuck,
            secondaryLabel: 'Server 2 (HD)',
            secondaryType: StreamSourceType.mp4,
            views: 7200,
          ),
          Episode(
            id: 'sg-s1-e2',
            seasonNumber: 1,
            episodeNumber: 2,
            title: 'Citadel of Cobalt Rings',
            description:
                'Inside the suspended library, the ancient archivist tests Mira\'s resolve against the shadow rift.',
            durationMinutes: 24,
            thumbnailUrl: 'assets/images/banner_starlight_mage.jpg',
            mp4Url: mp4BigBuck,
            secondaryUrl: '',
            secondaryLabel: 'Server 2',
            secondaryType: StreamSourceType.auto,
            views: 6640,
          ),
        ],
      ),
      AnimeItem(
        id: 'crimson-aegis-movie',
        title: 'Crimson Aegis: Final Horizon',
        subtitle: '紅のイージス • Theatrical Movie',
        description:
            'When orbital debris turns into a weaponized fleet, the last pilot of the crimson prototype Aegis-01 ascends through fire to defend Earth\'s final floating city.',
        type: AnimeType.movie,
        posterUrl: 'assets/images/poster_crimson_mecha.jpg',
        bannerUrl: 'assets/images/banner_crimson_mecha.jpg',
        year: 2026,
        rating: 9.1,
        maturityRating: 'TV-14',
        durationLabel: '1h 58m',
        studio: 'Ironworks Pictures',
        airingStatus: 'Completed',
        genres: ['Mecha', 'Sci-Fi', 'Action'],
        isPublished: true,
        isFeaturedHero: false,
        isTrending: true,
        top10Rank: 4,
        views: 11920,
        saves: 2610,
        movieMp4Url: mp4Tears,
        movieSecondaryUrl: mp4Sintel,
        movieSecondaryLabel: 'Server 2 (HD Mirror)',
        movieSecondaryType: StreamSourceType.mp4,
        createdAt: now.subtract(const Duration(days: 19)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      AnimeItem(
        id: 'sakura-crossing-movie',
        title: 'Before the Last Sakura',
        subtitle: '最後の桜の前に • Theatrical Movie',
        description:
            'Two classmates separated by time meet for thirty seconds each spring at a quiet rural railway crossing—until the day the warning bell refuses to stop.',
        type: AnimeType.movie,
        posterUrl: 'assets/images/poster_sakura_promise.jpg',
        bannerUrl: 'assets/images/banner_sakura_promise.jpg',
        year: 2025,
        rating: 9.5,
        maturityRating: 'PG',
        durationLabel: '1h 46m',
        studio: 'Twilight Canvas',
        airingStatus: 'Completed',
        genres: ['Romance', 'Drama', 'Slice of Life'],
        isPublished: true,
        isFeaturedHero: false,
        isTrending: true,
        top10Rank: 5,
        views: 10680,
        saves: 3890,
        movieMp4Url: mp4BigBuck,
        movieSecondaryUrl: mp4Joyrides,
        movieSecondaryLabel: 'Server 2',
        movieSecondaryType: StreamSourceType.mp4,
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      AnimeItem(
        id: 'abyss-blade-exorcist',
        title: 'Abyss Blade Chronicles',
        subtitle: '深淵の刃 • Season 2',
        description:
            'An emerald-eyed street hunter binds runaway curses behind sealed gates in modern Shibuya—until an ancient spirit offers him a dangerous alliance.',
        type: AnimeType.series,
        posterUrl: 'assets/images/poster_abyss_blade.jpg',
        bannerUrl: 'assets/images/banner_neon_ronin.jpg',
        year: 2026,
        rating: 8.9,
        maturityRating: 'TV-MA',
        durationLabel: '24m/ep',
        studio: 'Kurogane Works',
        airingStatus: 'Ongoing',
        genres: ['Supernatural', 'Action', 'Mystery'],
        isPublished: true,
        isTrending: false,
        top10Rank: 6,
        views: 9450,
        saves: 1980,
        createdAt: now.subtract(const Duration(days: 26)),
        updatedAt: now.subtract(const Duration(days: 2)),
        episodes: const [
          Episode(
            id: 'ab-s1-e1',
            seasonNumber: 1,
            episodeNumber: 1,
            title: 'Emerald Seal',
            description:
                'A cursed subway platform opens at midnight, dragging three commuters into the border realm.',
            durationMinutes: 23,
            thumbnailUrl: 'assets/images/banner_neon_ronin.jpg',
            mp4Url: mp4Elephants,
            secondaryUrl: mp4Subaru,
            secondaryLabel: 'Server 2',
            secondaryType: StreamSourceType.mp4,
            views: 9450,
          ),
        ],
      ),
      AnimeItem(
        id: 'eclipse-titan-zero',
        title: 'Eclipse Titan: Overdrive',
        subtitle: '日食タイタン • Movie',
        description:
            'Buried beneath the ash desert for a century, a crimson colossus wakes to face a solar storm capable of rewriting humanity\'s destiny.',
        type: AnimeType.movie,
        posterUrl: 'assets/images/poster_eclipse_titan.jpg',
        bannerUrl: 'assets/images/banner_crimson_mecha.jpg',
        year: 2026,
        rating: 8.7,
        maturityRating: 'TV-14',
        durationLabel: '2h 04m',
        studio: 'Ironworks Pictures',
        airingStatus: 'Completed',
        genres: ['Mecha', 'Action', 'Adventure'],
        isPublished: true,
        isTrending: false,
        top10Rank: 7,
        views: 7820,
        saves: 1410,
        movieMp4Url: mp4Sintel,
        movieSecondaryUrl: mp4Tears,
        movieSecondaryLabel: 'Server 2',
        movieSecondaryType: StreamSourceType.mp4,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      AnimeItem(
        id: 'void-oracle-draft',
        title: 'Void Oracle: Midnight Pact',
        subtitle: '虚空の巫女 • Draft Preview',
        description:
            'A secret society of dream-weavers tracks a forbidden violet comet heralding the return of the forgotten moon kingdom. Currently in admin draft review.',
        type: AnimeType.series,
        posterUrl: 'assets/images/poster_void_oracle.jpg',
        bannerUrl: 'assets/images/banner_starlight_mage.jpg',
        year: 2027,
        rating: 9.0,
        maturityRating: 'TV-14',
        durationLabel: '25m/ep',
        studio: 'Aether Animation',
        airingStatus: 'Upcoming',
        genres: ['Fantasy', 'Mystery', 'Supernatural'],
        isPublished: false, // Draft to demonstrate Publish/Unpublish workflow
        isTrending: false,
        views: 0,
        saves: 0,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        episodes: const [
          Episode(
            id: 'vo-s1-e1',
            seasonNumber: 1,
            episodeNumber: 1,
            title: 'Omen of the Violet Moon',
            description:
                'Pilot episode uploaded for owner review prior to public release.',
            durationMinutes: 25,
            thumbnailUrl: 'assets/images/banner_starlight_mage.jpg',
            mp4Url: mp4Subaru,
            secondaryUrl: '',
            secondaryLabel: 'Server 2',
            secondaryType: StreamSourceType.auto,
          ),
        ],
      ),
    ];
  }

  static List<AppUser> initialAdmins() {
    final now = DateTime.now();
    return [
      AppUser(
        id: 'owner-primary',
        email: ownerEmail,
        displayName: 'AniStrime Owner',
        role: UserRole.owner,
        canPublish: true,
        canDelete: true,
        canViewAnalytics: true,
        joinedAt: now.subtract(const Duration(days: 90)),
        lastActiveAt: now,
      ),
    ];
  }

  static List<ActivityLog> initialLogs() {
    final now = DateTime.now();
    return [
      ActivityLog(
        id: 'log-1',
        action: 'Published',
        target: 'Shadow Blade Zero',
        actorEmail: ownerEmail,
        timestamp: now.subtract(const Duration(hours: 2)),
        category: 'publish',
      ),
      ActivityLog(
        id: 'log-2',
        action: 'Added Movie',
        target: 'Crimson Aegis: Final Horizon',
        actorEmail: ownerEmail,
        timestamp: now.subtract(const Duration(hours: 6)),
        category: 'create',
      ),
      ActivityLog(
        id: 'log-3',
        action: 'Saved Draft',
        target: 'Void Oracle: Midnight Pact',
        actorEmail: ownerEmail,
        timestamp: now.subtract(const Duration(days: 1)),
        category: 'create',
      ),
      ActivityLog(
        id: 'log-4',
        action: 'Updated Stream Link',
        target: 'Neon Ronin 2099 (Server 2)',
        actorEmail: ownerEmail,
        timestamp: now.subtract(const Duration(days: 2)),
        category: 'admin',
      ),
    ];
  }

  static List<int> initialWeeklyViews() => [
    8420,
    9850,
    11200,
    10480,
    13960,
    16240,
    18150,
  ];
}
