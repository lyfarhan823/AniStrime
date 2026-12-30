enum AnimeType { series, movie }

enum StreamSourceType { auto, mp4, hls, embed }

enum UserRole { owner, admin, editor, member }

class Episode {
  final String id;
  final int seasonNumber;
  final int episodeNumber;
  final String title;
  final String description;
  final int durationMinutes;
  final String thumbnailUrl;
  final String mp4Url;
  final String secondaryUrl;
  final String secondaryLabel;
  final StreamSourceType secondaryType;
  final int views;

  const Episode({
    required this.id,
    this.seasonNumber = 1,
    required this.episodeNumber,
    required this.title,
    required this.description,
    this.durationMinutes = 24,
    required this.thumbnailUrl,
    required this.mp4Url,
    this.secondaryUrl = '',
    this.secondaryLabel = 'Server 2',
    this.secondaryType = StreamSourceType.auto,
    this.views = 0,
  });

  Episode copyWith({
    String? id,
    int? seasonNumber,
    int? episodeNumber,
    String? title,
    String? description,
    int? durationMinutes,
    String? thumbnailUrl,
    String? mp4Url,
    String? secondaryUrl,
    String? secondaryLabel,
    StreamSourceType? secondaryType,
    int? views,
  }) {
    return Episode(
      id: id ?? this.id,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mp4Url: mp4Url ?? this.mp4Url,
      secondaryUrl: secondaryUrl ?? this.secondaryUrl,
      secondaryLabel: secondaryLabel ?? this.secondaryLabel,
      secondaryType: secondaryType ?? this.secondaryType,
      views: views ?? this.views,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'seasonNumber': seasonNumber,
    'episodeNumber': episodeNumber,
    'title': title,
    'description': description,
    'durationMinutes': durationMinutes,
    'thumbnailUrl': thumbnailUrl,
    'mp4Url': mp4Url,
    'secondaryUrl': secondaryUrl,
    'secondaryLabel': secondaryLabel,
    'secondaryType': secondaryType.name,
    'views': views,
  };

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: json['id'] as String,
    seasonNumber: (json['seasonNumber'] as num?)?.toInt() ?? 1,
    episodeNumber: (json['episodeNumber'] as num?)?.toInt() ?? 1,
    title: json['title'] as String? ?? 'Episode',
    description: json['description'] as String? ?? '',
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 24,
    thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
    mp4Url: json['mp4Url'] as String? ?? '',
    secondaryUrl: json['secondaryUrl'] as String? ?? '',
    secondaryLabel: json['secondaryLabel'] as String? ?? 'Server 2',
    secondaryType: StreamSourceType.values.firstWhere(
      (e) => e.name == (json['secondaryType'] as String? ?? 'auto'),
      orElse: () => StreamSourceType.auto,
    ),
    views: (json['views'] as num?)?.toInt() ?? 0,
  );
}

class AnimeItem {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final AnimeType type;
  final String posterUrl;
  final String bannerUrl;
  final int year;
  final double rating;
  final String maturityRating;
  final String durationLabel;
  final String studio;
  final String airingStatus;
  final List<String> genres;
  final bool isPublished;
  final bool isFeaturedHero;
  final bool isTrending;
  final int? top10Rank;
  final int views;
  final int saves;
  final String movieMp4Url;
  final String movieSecondaryUrl;
  final String movieSecondaryLabel;
  final StreamSourceType movieSecondaryType;
  final List<Episode> episodes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnimeItem({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.description,
    required this.type,
    required this.posterUrl,
    required this.bannerUrl,
    required this.year,
    this.rating = 8.5,
    this.maturityRating = 'TV-14',
    this.durationLabel = '24m/ep',
    this.studio = 'AniStrime Studios',
    this.airingStatus = 'Ongoing',
    required this.genres,
    this.isPublished = true,
    this.isFeaturedHero = false,
    this.isTrending = false,
    this.top10Rank,
    this.views = 0,
    this.saves = 0,
    this.movieMp4Url = '',
    this.movieSecondaryUrl = '',
    this.movieSecondaryLabel = 'Server 2',
    this.movieSecondaryType = StreamSourceType.auto,
    this.episodes = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  int get matchPercent => (rating * 10).clamp(65, 99).round();

  bool get hasSecondaryLink {
    if (type == AnimeType.movie) return movieSecondaryUrl.trim().isNotEmpty;
    return episodes.any((e) => e.secondaryUrl.trim().isNotEmpty);
  }

  List<int> get seasons {
    final set = episodes.map((e) => e.seasonNumber).toSet().toList()..sort();
    return set.isEmpty ? [1] : set;
  }

  AnimeItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    AnimeType? type,
    String? posterUrl,
    String? bannerUrl,
    int? year,
    double? rating,
    String? maturityRating,
    String? durationLabel,
    String? studio,
    String? airingStatus,
    List<String>? genres,
    bool? isPublished,
    bool? isFeaturedHero,
    bool? isTrending,
    int? top10Rank,
    bool clearTop10 = false,
    int? views,
    int? saves,
    String? movieMp4Url,
    String? movieSecondaryUrl,
    String? movieSecondaryLabel,
    StreamSourceType? movieSecondaryType,
    List<Episode>? episodes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnimeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      type: type ?? this.type,
      posterUrl: posterUrl ?? this.posterUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      maturityRating: maturityRating ?? this.maturityRating,
      durationLabel: durationLabel ?? this.durationLabel,
      studio: studio ?? this.studio,
      airingStatus: airingStatus ?? this.airingStatus,
      genres: genres ?? this.genres,
      isPublished: isPublished ?? this.isPublished,
      isFeaturedHero: isFeaturedHero ?? this.isFeaturedHero,
      isTrending: isTrending ?? this.isTrending,
      top10Rank: clearTop10 ? null : (top10Rank ?? this.top10Rank),
      views: views ?? this.views,
      saves: saves ?? this.saves,
      movieMp4Url: movieMp4Url ?? this.movieMp4Url,
      movieSecondaryUrl: movieSecondaryUrl ?? this.movieSecondaryUrl,
      movieSecondaryLabel: movieSecondaryLabel ?? this.movieSecondaryLabel,
      movieSecondaryType: movieSecondaryType ?? this.movieSecondaryType,
      episodes: episodes ?? this.episodes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'type': type.name,
    'posterUrl': posterUrl,
    'bannerUrl': bannerUrl,
    'year': year,
    'rating': rating,
    'maturityRating': maturityRating,
    'durationLabel': durationLabel,
    'studio': studio,
    'airingStatus': airingStatus,
    'genres': genres,
    'isPublished': isPublished,
    'isFeaturedHero': isFeaturedHero,
    'isTrending': isTrending,
    'top10Rank': top10Rank,
    'views': views,
    'saves': saves,
    'movieMp4Url': movieMp4Url,
    'movieSecondaryUrl': movieSecondaryUrl,
    'movieSecondaryLabel': movieSecondaryLabel,
    'movieSecondaryType': movieSecondaryType.name,
    'episodes': episodes.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory AnimeItem.fromJson(Map<String, dynamic> json) => AnimeItem(
    id: json['id'] as String,
    title: json['title'] as String? ?? 'Untitled',
    subtitle: json['subtitle'] as String? ?? '',
    description: json['description'] as String? ?? '',
    type: (json['type'] as String?) == 'movie'
        ? AnimeType.movie
        : AnimeType.series,
    posterUrl: json['posterUrl'] as String? ?? '',
    bannerUrl: json['bannerUrl'] as String? ?? '',
    year: (json['year'] as num?)?.toInt() ?? 2026,
    rating: (json['rating'] as num?)?.toDouble() ?? 8.5,
    maturityRating: json['maturityRating'] as String? ?? 'TV-14',
    durationLabel: json['durationLabel'] as String? ?? '24m/ep',
    studio: json['studio'] as String? ?? 'AniStrime Studios',
    airingStatus: json['airingStatus'] as String? ?? 'Ongoing',
    genres: (json['genres'] as List?)?.map((e) => e.toString()).toList() ?? [],
    isPublished: json['isPublished'] as bool? ?? true,
    isFeaturedHero: json['isFeaturedHero'] as bool? ?? false,
    isTrending: json['isTrending'] as bool? ?? false,
    top10Rank: (json['top10Rank'] as num?)?.toInt(),
    views: (json['views'] as num?)?.toInt() ?? 0,
    saves: (json['saves'] as num?)?.toInt() ?? 0,
    movieMp4Url: json['movieMp4Url'] as String? ?? '',
    movieSecondaryUrl: json['movieSecondaryUrl'] as String? ?? '',
    movieSecondaryLabel: json['movieSecondaryLabel'] as String? ?? 'Server 2',
    movieSecondaryType: StreamSourceType.values.firstWhere(
      (e) => e.name == (json['movieSecondaryType'] as String? ?? 'auto'),
      orElse: () => StreamSourceType.auto,
    ),
    episodes:
        (json['episodes'] as List?)
            ?.map((e) => Episode.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [],
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );
}

class AppUser {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final UserRole role;
  final bool isLiveGoogleAuth;
  final bool canPublish;
  final bool canDelete;
  final bool canViewAnalytics;
  final DateTime joinedAt;
  final DateTime lastActiveAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.role,
    this.isLiveGoogleAuth = false,
    this.canPublish = false,
    this.canDelete = false,
    this.canViewAnalytics = false,
    required this.joinedAt,
    required this.lastActiveAt,
  });

  bool get isOwner => role == UserRole.owner;
  bool get isAdminOrOwner =>
      role == UserRole.owner ||
      role == UserRole.admin ||
      role == UserRole.editor;

  String get roleLabel {
    switch (role) {
      case UserRole.owner:
        return 'OWNER';
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.editor:
        return 'EDITOR';
      case UserRole.member:
        return 'MEMBER';
    }
  }

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    UserRole? role,
    bool? isLiveGoogleAuth,
    bool? canPublish,
    bool? canDelete,
    bool? canViewAnalytics,
    DateTime? lastActiveAt,
  }) {
    return AppUser(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      isLiveGoogleAuth: isLiveGoogleAuth ?? this.isLiveGoogleAuth,
      canPublish: canPublish ?? this.canPublish,
      canDelete: canDelete ?? this.canDelete,
      canViewAnalytics: canViewAnalytics ?? this.canViewAnalytics,
      joinedAt: joinedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'role': role.name,
    'isLiveGoogleAuth': isLiveGoogleAuth,
    'canPublish': canPublish,
    'canDelete': canDelete,
    'canViewAnalytics': canViewAnalytics,
    'joinedAt': joinedAt.toIso8601String(),
    'lastActiveAt': lastActiveAt.toIso8601String(),
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String? ?? 'AniStrime User',
    photoUrl: json['photoUrl'] as String?,
    role: UserRole.values.firstWhere(
      (r) => r.name == (json['role'] as String? ?? 'member'),
      orElse: () => UserRole.member,
    ),
    isLiveGoogleAuth: json['isLiveGoogleAuth'] as bool? ?? false,
    canPublish: json['canPublish'] as bool? ?? false,
    canDelete: json['canDelete'] as bool? ?? false,
    canViewAnalytics: json['canViewAnalytics'] as bool? ?? false,
    joinedAt:
        DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.now(),
    lastActiveAt:
        DateTime.tryParse(json['lastActiveAt'] as String? ?? '') ??
        DateTime.now(),
  );
}

class WatchProgress {
  final String animeId;
  final String episodeId;
  final int positionSeconds;
  final int durationSeconds;
  final DateTime updatedAt;

  const WatchProgress({
    required this.animeId,
    required this.episodeId,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.updatedAt,
  });

  double get fraction => durationSeconds <= 0
      ? 0.0
      : (positionSeconds / durationSeconds).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
    'animeId': animeId,
    'episodeId': episodeId,
    'positionSeconds': positionSeconds,
    'durationSeconds': durationSeconds,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory WatchProgress.fromJson(Map<String, dynamic> json) => WatchProgress(
    animeId: json['animeId'] as String,
    episodeId: json['episodeId'] as String? ?? '',
    positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
    durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );
}

class ActivityLog {
  final String id;
  final String action;
  final String target;
  final String actorEmail;
  final DateTime timestamp;
  final String category; // publish, create, delete, admin, view, auth

  const ActivityLog({
    required this.id,
    required this.action,
    required this.target,
    required this.actorEmail,
    required this.timestamp,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'action': action,
    'target': target,
    'actorEmail': actorEmail,
    'timestamp': timestamp.toIso8601String(),
    'category': category,
  };

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
    id: json['id'] as String,
    action: json['action'] as String,
    target: json['target'] as String,
    actorEmail: json['actorEmail'] as String,
    timestamp:
        DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    category: json['category'] as String? ?? 'info',
  );
}

class AppSettings {
  static const String defaultTmdbApiKey = 'e5217b19ceb4f642777872376eee47a5';

  final bool secondaryServerEnabled;
  final String secondaryServerLabel;
  final StreamSourceType secondaryServerDefaultType;
  final int defaultServerSlot; // 1 = MP4, 2 = Secondary
  final String announcementBanner;
  final bool maintenanceMode;
  final bool autoplayNext;
  final String tmdbApiKey;

  const AppSettings({
    this.secondaryServerEnabled = true,
    this.secondaryServerLabel = 'Server 2 (Backup)',
    this.secondaryServerDefaultType = StreamSourceType.auto,
    this.defaultServerSlot = 1,
    this.announcementBanner = '',
    this.maintenanceMode = false,
    this.autoplayNext = true,
    this.tmdbApiKey = defaultTmdbApiKey,
  });

  AppSettings copyWith({
    bool? secondaryServerEnabled,
    String? secondaryServerLabel,
    StreamSourceType? secondaryServerDefaultType,
    int? defaultServerSlot,
    String? announcementBanner,
    bool? maintenanceMode,
    bool? autoplayNext,
    String? tmdbApiKey,
  }) {
    return AppSettings(
      secondaryServerEnabled:
          secondaryServerEnabled ?? this.secondaryServerEnabled,
      secondaryServerLabel: secondaryServerLabel ?? this.secondaryServerLabel,
      secondaryServerDefaultType:
          secondaryServerDefaultType ?? this.secondaryServerDefaultType,
      defaultServerSlot: defaultServerSlot ?? this.defaultServerSlot,
      announcementBanner: announcementBanner ?? this.announcementBanner,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      autoplayNext: autoplayNext ?? this.autoplayNext,
      tmdbApiKey: tmdbApiKey ?? this.tmdbApiKey,
    );
  }

  Map<String, dynamic> toJson() => {
    'secondaryServerEnabled': secondaryServerEnabled,
    'secondaryServerLabel': secondaryServerLabel,
    'secondaryServerDefaultType': secondaryServerDefaultType.name,
    'defaultServerSlot': defaultServerSlot,
    'announcementBanner': announcementBanner,
    'maintenanceMode': maintenanceMode,
    'autoplayNext': autoplayNext,
    'tmdbApiKey': tmdbApiKey,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    secondaryServerEnabled: json['secondaryServerEnabled'] as bool? ?? true,
    secondaryServerLabel:
        json['secondaryServerLabel'] as String? ?? 'Server 2 (Backup)',
    secondaryServerDefaultType: StreamSourceType.values.firstWhere(
      (e) =>
          e.name == (json['secondaryServerDefaultType'] as String? ?? 'auto'),
      orElse: () => StreamSourceType.auto,
    ),
    defaultServerSlot: (json['defaultServerSlot'] as num?)?.toInt() ?? 1,
    announcementBanner: json['announcementBanner'] as String? ?? '',
    maintenanceMode: json['maintenanceMode'] as bool? ?? false,
    autoplayNext: json['autoplayNext'] as bool? ?? true,
    tmdbApiKey:
        (json['tmdbApiKey'] as String?)?.trim().isNotEmpty == true
        ? (json['tmdbApiKey'] as String).trim()
        : defaultTmdbApiKey,
  );
}
