import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  static const String _kCatalogKey = 'anistrime_catalog_v1';
  static const String _kUserKey = 'anistrime_user_v1';
  static const String _kUsersDbKey = 'anistrime_users_db_v1';
  static const String _kWatchlistKey = 'anistrime_watchlist_v1';
  static const String _kRemindersKey = 'anistrime_reminders_v1';
  static const String _kProgressKey = 'anistrime_progress_v1';
  static const String _kLogsKey = 'anistrime_logs_v1';
  static const String _kSettingsKey = 'anistrime_settings_v1';
  static const String _kWeeklyViewsKey = 'anistrime_weekly_views_v1';

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  List<AnimeItem> _catalog = [];
  List<AppUser> _registeredUsers = [];
  AppUser? _currentUser;
  Set<String> _myListIds = {};
  Set<String> _reminderIds = {};
  Map<String, WatchProgress> _progressMap = {};
  List<ActivityLog> _logs = [];
  AppSettings _settings = const AppSettings();
  List<int> _weeklyViews = [];
  int _selectedNavIndex = 0;

  // Getters
  List<AnimeItem> get allCatalog => List.unmodifiable(_catalog);
  List<AnimeItem> get publishedCatalog =>
      _catalog.where((a) => a.isPublished).toList();
  List<AnimeItem> get draftCatalog =>
      _catalog.where((a) => !a.isPublished).toList();
  List<AppUser> get registeredUsers => List.unmodifiable(_registeredUsers);
  AppUser? get currentUser => _currentUser;
  Set<String> get myListIds => Set.unmodifiable(_myListIds);
  Set<String> get reminderIds => Set.unmodifiable(_reminderIds);
  List<ActivityLog> get logs => List.unmodifiable(_logs);
  AppSettings get settings => _settings;
  List<int> get weeklyViews => List.unmodifiable(_weeklyViews);
  int get selectedNavIndex => _selectedNavIndex;

  bool get isSignedIn => _currentUser != null;
  bool get isOwner =>
      _currentUser != null &&
      _currentUser!.email.trim().toLowerCase() ==
          AniSeedData.ownerEmail.toLowerCase();
  bool get canAccessAdminPanel =>
      _currentUser != null && (isOwner || _currentUser!.isAdminOrOwner);

  AnimeItem? get featuredHero {
    final heroes = publishedCatalog.where((a) => a.isFeaturedHero).toList();
    if (heroes.isNotEmpty) return heroes.first;
    return publishedCatalog.isNotEmpty ? publishedCatalog.first : null;
  }

  List<AnimeItem> get trendingList =>
      publishedCatalog.where((a) => a.isTrending).toList();

  List<AnimeItem> get top10List {
    final list = publishedCatalog.where((a) => a.top10Rank != null).toList();
    list.sort((a, b) => (a.top10Rank ?? 99).compareTo(b.top10Rank ?? 99));
    return list;
  }

  List<AnimeItem> get movieList =>
      publishedCatalog.where((a) => a.type == AnimeType.movie).toList();

  List<AnimeItem> get seriesList =>
      publishedCatalog.where((a) => a.type == AnimeType.series).toList();

  List<AnimeItem> get myListItems =>
      publishedCatalog.where((a) => _myListIds.contains(a.id)).toList();

  List<WatchProgress> get continueWatchingList {
    final items = _progressMap.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items.where((p) {
      return publishedCatalog.any((a) => a.id == p.animeId);
    }).toList();
  }

  int get totalViews => _catalog.fold(0, (sum, item) => sum + item.views);
  int get totalSaves => _catalog.fold(0, (sum, item) => sum + item.saves);
  int get totalEpisodes =>
      _catalog.fold(0, (sum, item) => sum + item.episodes.length);
  int get totalAdmins =>
      _registeredUsers.where((u) => u.isAdminOrOwner).length;

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    // Load catalog
    final catalogRaw = prefs.getString(_kCatalogKey);
    if (catalogRaw != null && catalogRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(catalogRaw) as List;
        _catalog = decoded
            .map((e) => AnimeItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        _catalog = AniSeedData.initialCatalog();
      }
    } else {
      _catalog = AniSeedData.initialCatalog();
    }

    // Load users db
    final usersRaw = prefs.getString(_kUsersDbKey);
    if (usersRaw != null && usersRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(usersRaw) as List;
        _registeredUsers = decoded
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        _registeredUsers = AniSeedData.initialAdmins();
      }
    } else {
      _registeredUsers = AniSeedData.initialAdmins();
    }
    _ensureOwnerRecord();

    // Load current user
    final userRaw = prefs.getString(_kUserKey);
    if (userRaw != null && userRaw.isNotEmpty) {
      try {
        final user = AppUser.fromJson(
          Map<String, dynamic>.from(jsonDecode(userRaw) as Map),
        );
        _currentUser = _resolveUserRole(user);
      } catch (_) {
        _currentUser = null;
      }
    }

    // Load watchlist & reminders
    _myListIds = (prefs.getStringList(_kWatchlistKey) ?? []).toSet();
    _reminderIds = (prefs.getStringList(_kRemindersKey) ?? []).toSet();

    // Load progress
    final progressRaw = prefs.getString(_kProgressKey);
    if (progressRaw != null && progressRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(progressRaw) as Map<String, dynamic>;
        _progressMap = decoded.map(
          (k, v) => MapEntry(
            k,
            WatchProgress.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
      } catch (_) {
        _progressMap = {};
      }
    } else {
      // Seed one sample continue-watching item so Home feels alive
      _progressMap = {
        'shadow-blade-zero': WatchProgress(
          animeId: 'shadow-blade-zero',
          episodeId: 'sbz-s1-e1',
          positionSeconds: 420,
          durationSeconds: 1440,
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      };
    }

    // Load logs
    final logsRaw = prefs.getString(_kLogsKey);
    if (logsRaw != null && logsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(logsRaw) as List;
        _logs = decoded
            .map(
              (e) => ActivityLog.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      } catch (_) {
        _logs = AniSeedData.initialLogs();
      }
    } else {
      _logs = AniSeedData.initialLogs();
    }

    // Load settings
    final settingsRaw = prefs.getString(_kSettingsKey);
    if (settingsRaw != null && settingsRaw.isNotEmpty) {
      try {
        _settings = AppSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(settingsRaw) as Map),
        );
      } catch (_) {
        _settings = const AppSettings();
      }
    }

    // Load weekly views
    final weeklyRaw = prefs.getStringList(_kWeeklyViewsKey);
    if (weeklyRaw != null && weeklyRaw.length == 7) {
      _weeklyViews = weeklyRaw.map((e) => int.tryParse(e) ?? 0).toList();
    } else {
      _weeklyViews = AniSeedData.initialWeeklyViews();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void _ensureOwnerRecord() {
    final idx = _registeredUsers.indexWhere(
      (u) => u.email.toLowerCase() == AniSeedData.ownerEmail.toLowerCase(),
    );
    if (idx == -1) {
      _registeredUsers.insert(0, AniSeedData.initialAdmins().first);
    } else {
      _registeredUsers[idx] = _registeredUsers[idx].copyWith(
        role: UserRole.owner,
        canPublish: true,
        canDelete: true,
        canViewAnalytics: true,
      );
    }
  }

  AppUser _resolveUserRole(AppUser user) {
    final email = user.email.trim().toLowerCase();
    if (email == AniSeedData.ownerEmail.toLowerCase()) {
      return user.copyWith(
        role: UserRole.owner,
        canPublish: true,
        canDelete: true,
        canViewAnalytics: true,
        lastActiveAt: DateTime.now(),
      );
    }
    final existing = _registeredUsers
        .where((u) => u.email.toLowerCase() == email)
        .firstOrNull;
    if (existing != null) {
      return user.copyWith(
        role: existing.role,
        canPublish: existing.canPublish,
        canDelete: existing.canDelete,
        canViewAnalytics: existing.canViewAnalytics,
        lastActiveAt: DateTime.now(),
      );
    }
    return user.copyWith(lastActiveAt: DateTime.now());
  }

  /// Attempts native Google Sign-In via google_sign_in plugin.
  /// Returns null on success, or an error/info code when Firebase OAuth SHA-1
  /// has not yet been configured for this APK build.
  Future<String?> signInWithGoogleNative() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return 'cancelled';
      }
      final now = DateTime.now();
      final user = AppUser(
        id: account.id,
        email: account.email.trim().toLowerCase(),
        displayName: (account.displayName ?? account.email.split('@').first)
            .trim(),
        photoUrl: account.photoUrl,
        role: UserRole.member,
        isLiveGoogleAuth: true,
        joinedAt: now,
        lastActiveAt: now,
      );
      await _commitSignedInUser(user);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Transparent preview Google account sign-in (used when google-services.json
  /// / OAuth SHA-1 is not yet linked to this APK).
  Future<void> signInWithPreviewEmail({
    required String email,
    String? displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    final now = DateTime.now();
    final name = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : normalized == AniSeedData.ownerEmail.toLowerCase()
        ? 'AniStrime Owner'
        : normalized.split('@').first;
    final user = AppUser(
      id: 'preview_${normalized.hashCode}',
      email: normalized,
      displayName: name,
      role: UserRole.member,
      isLiveGoogleAuth: false,
      joinedAt: now,
      lastActiveAt: now,
    );
    await _commitSignedInUser(user);
  }

  Future<void> _commitSignedInUser(AppUser rawUser) async {
    final resolved = _resolveUserRole(rawUser);
    _currentUser = resolved;

    final idx = _registeredUsers.indexWhere(
      (u) => u.email.toLowerCase() == resolved.email.toLowerCase(),
    );
    if (idx == -1) {
      _registeredUsers.add(resolved);
    } else {
      _registeredUsers[idx] = resolved;
    }

    _addLog(
      action: resolved.isOwner ? 'Owner Signed In' : 'User Signed In',
      target:
          '${resolved.email}${resolved.isLiveGoogleAuth ? " (Google OAuth)" : " (Preview)"}',
      category: 'auth',
    );
    await _saveAll();
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserKey);
    notifyListeners();
  }

  // Watchlist & Reminders
  Future<void> toggleMyList(String animeId) async {
    final idx = _catalog.indexWhere((a) => a.id == animeId);
    if (_myListIds.contains(animeId)) {
      _myListIds.remove(animeId);
      if (idx != -1 && _catalog[idx].saves > 0) {
        _catalog[idx] = _catalog[idx].copyWith(saves: _catalog[idx].saves - 1);
      }
    } else {
      _myListIds.add(animeId);
      if (idx != -1) {
        _catalog[idx] = _catalog[idx].copyWith(saves: _catalog[idx].saves + 1);
      }
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> toggleReminder(String animeId) async {
    if (_reminderIds.contains(animeId)) {
      _reminderIds.remove(animeId);
    } else {
      _reminderIds.add(animeId);
    }
    await _saveAll();
    notifyListeners();
  }

  // Playback progress & analytics
  Future<void> recordView(String animeId, {String? episodeId}) async {
    final idx = _catalog.indexWhere((a) => a.id == animeId);
    if (idx == -1) return;

    var item = _catalog[idx];
    item = item.copyWith(views: item.views + 1);
    if (episodeId != null && item.episodes.isNotEmpty) {
      final eps = item.episodes.map((e) {
        if (e.id == episodeId) return e.copyWith(views: e.views + 1);
        return e;
      }).toList();
      item = item.copyWith(episodes: eps);
    }
    _catalog[idx] = item;
    if (_weeklyViews.isNotEmpty) {
      _weeklyViews[_weeklyViews.length - 1] += 1;
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> saveProgress({
    required String animeId,
    required String episodeId,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    _progressMap[animeId] = WatchProgress(
      animeId: animeId,
      episodeId: episodeId,
      positionSeconds: positionSeconds,
      durationSeconds: durationSeconds,
      updatedAt: DateTime.now(),
    );
    await _saveAll();
    notifyListeners();
  }

  WatchProgress? progressFor(String animeId) => _progressMap[animeId];

  // Admin / Owner CRUD
  Future<void> upsertAnime(AnimeItem item, {bool isNew = false}) async {
    if (!canAccessAdminPanel) return;

    // Ensure only one hero banner at a time if featured is enabled
    if (item.isFeaturedHero) {
      _catalog = _catalog
          .map(
            (a) => a.id == item.id ? a : a.copyWith(isFeaturedHero: false),
          )
          .toList();
    }

    final idx = _catalog.indexWhere((a) => a.id == item.id);
    if (idx == -1) {
      _catalog.insert(0, item);
      _addLog(
        action: item.isPublished ? 'Added & Published' : 'Created Draft',
        target: item.title,
        category: 'create',
      );
    } else {
      _catalog[idx] = item.copyWith(updatedAt: DateTime.now());
      _addLog(
        action: isNew ? 'Added Anime' : 'Updated Card',
        target: item.title,
        category: 'create',
      );
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> togglePublish(String animeId) async {
    if (!canAccessAdminPanel) return;
    final idx = _catalog.indexWhere((a) => a.id == animeId);
    if (idx == -1) return;
    final next = !_catalog[idx].isPublished;
    _catalog[idx] = _catalog[idx].copyWith(
      isPublished: next,
      updatedAt: DateTime.now(),
    );
    _addLog(
      action: next ? 'Published' : 'Unpublished',
      target: _catalog[idx].title,
      category: 'publish',
    );
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteAnime(String animeId) async {
    if (!canAccessAdminPanel) return;
    final item = _catalog.where((a) => a.id == animeId).firstOrNull;
    if (item == null) return;
    _catalog.removeWhere((a) => a.id == animeId);
    _myListIds.remove(animeId);
    _progressMap.remove(animeId);
    _addLog(
      action: 'Deleted Title',
      target: item.title,
      category: 'delete',
    );
    await _saveAll();
    notifyListeners();
  }

  // Owner Role & Admin Management
  Future<void> addOrUpdateAdmin({
    required String email,
    required String displayName,
    required UserRole role,
    bool canPublish = true,
    bool canDelete = true,
    bool canViewAnalytics = true,
  }) async {
    if (!isOwner) return;
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty ||
        normalized == AniSeedData.ownerEmail.toLowerCase()) {
      return;
    }
    final now = DateTime.now();
    final idx = _registeredUsers.indexWhere(
      (u) => u.email.toLowerCase() == normalized,
    );
    if (idx == -1) {
      _registeredUsers.add(
        AppUser(
          id: 'admin_${normalized.hashCode}',
          email: normalized,
          displayName: displayName.trim().isEmpty
              ? normalized.split('@').first
              : displayName.trim(),
          role: role,
          canPublish: canPublish,
          canDelete: canDelete,
          canViewAnalytics: canViewAnalytics,
          joinedAt: now,
          lastActiveAt: now,
        ),
      );
    } else {
      _registeredUsers[idx] = _registeredUsers[idx].copyWith(
        displayName: displayName.trim().isEmpty
            ? _registeredUsers[idx].displayName
            : displayName.trim(),
        role: role,
        canPublish: canPublish,
        canDelete: canDelete,
        canViewAnalytics: canViewAnalytics,
      );
    }
    if (_currentUser != null &&
        _currentUser!.email.toLowerCase() == normalized) {
      _currentUser = _resolveUserRole(_currentUser!);
    }
    _addLog(
      action: 'Updated ${role.name.toUpperCase()}',
      target: normalized,
      category: 'admin',
    );
    await _saveAll();
    notifyListeners();
  }

  Future<void> removeAdmin(String email) async {
    if (!isOwner) return;
    final normalized = email.trim().toLowerCase();
    if (normalized == AniSeedData.ownerEmail.toLowerCase()) return;
    final idx = _registeredUsers.indexWhere(
      (u) => u.email.toLowerCase() == normalized,
    );
    if (idx == -1) return;
    _registeredUsers[idx] = _registeredUsers[idx].copyWith(
      role: UserRole.member,
      canPublish: false,
      canDelete: false,
      canViewAnalytics: false,
    );
    _addLog(
      action: 'Revoked Admin',
      target: normalized,
      category: 'admin',
    );
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    if (!canAccessAdminPanel) return;
    _settings = next;
    _addLog(
      action: 'Updated Settings',
      target: 'Streaming & App Config',
      category: 'admin',
    );
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateViewerAutoplay(bool autoplay) async {
    _settings = _settings.copyWith(autoplayNext: autoplay);
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateDefaultServer(int slot) async {
    _settings = _settings.copyWith(defaultServerSlot: slot);
    await _saveAll();
    notifyListeners();
  }

  String exportCatalogJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'AniStrime',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'catalog': _catalog.map((e) => e.toJson()).toList(),
    });
  }

  Future<String?> importCatalogJson(String rawJson) async {
    if (!canAccessAdminPanel) return 'Unauthorized';
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final list = decoded['catalog'] as List?;
      if (list == null) return 'Missing "catalog" array in JSON.';
      final imported = list
          .map((e) => AnimeItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _catalog = imported;
      if (decoded['settings'] is Map) {
        _settings = AppSettings.fromJson(
          Map<String, dynamic>.from(decoded['settings'] as Map),
        );
      }
      _addLog(
        action: 'Imported Backup',
        target: '${imported.length} titles',
        category: 'admin',
      );
      await _saveAll();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Invalid JSON format: $e';
    }
  }

  void _addLog({
    required String action,
    required String target,
    required String category,
  }) {
    _logs.insert(
      0,
      ActivityLog(
        id: 'log_${DateTime.now().microsecondsSinceEpoch}',
        action: action,
        target: target,
        actorEmail: _currentUser?.email ?? 'system',
        timestamp: DateTime.now(),
        category: category,
      ),
    );
    if (_logs.length > 40) {
      _logs = _logs.sublist(0, 40);
    }
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kCatalogKey,
      jsonEncode(_catalog.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kUsersDbKey,
      jsonEncode(_registeredUsers.map((e) => e.toJson()).toList()),
    );
    if (_currentUser != null) {
      await prefs.setString(_kUserKey, jsonEncode(_currentUser!.toJson()));
    }
    await prefs.setStringList(_kWatchlistKey, _myListIds.toList());
    await prefs.setStringList(_kRemindersKey, _reminderIds.toList());
    await prefs.setString(
      _kProgressKey,
      jsonEncode(_progressMap.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await prefs.setString(
      _kLogsKey,
      jsonEncode(_logs.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(_kSettingsKey, jsonEncode(_settings.toJson()));
    await prefs.setStringList(
      _kWeeklyViewsKey,
      _weeklyViews.map((e) => e.toString()).toList(),
    );
  }
}
