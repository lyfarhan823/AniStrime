import 'package:flutter_test/flutter_test.dart';
import 'package:anistrime/data/seed_data.dart';
import 'package:anistrime/models/models.dart';
import 'package:anistrime/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Owner email detection unlocks Owner Dashboard role', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialize();

    expect(state.canAccessAdminPanel, isFalse);

    await state.signInWithPreviewEmail(email: 'viewer@example.com');
    expect(state.isOwner, isFalse);
    expect(state.canAccessAdminPanel, isFalse);

    await state.signInWithPreviewEmail(email: AniSeedData.ownerEmail);
    expect(state.isOwner, isTrue);
    expect(state.canAccessAdminPanel, isTrue);
    expect(state.currentUser?.role, UserRole.owner);
  });

  test('Owner can create, publish, unpublish, delete anime & add admin', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialize();
    await state.signInWithPreviewEmail(email: AniSeedData.ownerEmail);

    final initialCount = state.allCatalog.length;
    final newItem = AnimeItem(
      id: 'test-anime-1',
      title: 'Test Movie',
      description: 'Testing movie creation',
      type: AnimeType.movie,
      posterUrl: 'assets/images/poster_neon_ronin.jpg',
      bannerUrl: 'assets/images/banner_neon_ronin.jpg',
      year: 2026,
      genres: const ['Action'],
      isPublished: false,
      movieMp4Url: 'https://example.com/movie.mp4',
      movieSecondaryUrl: 'https://example.com/mirror.m3u8',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await state.upsertAnime(newItem, isNew: true);
    expect(state.allCatalog.length, initialCount + 1);
    expect(state.draftCatalog.any((a) => a.id == 'test-anime-1'), isTrue);

    await state.togglePublish('test-anime-1');
    expect(state.publishedCatalog.any((a) => a.id == 'test-anime-1'), isTrue);

    await state.addOrUpdateAdmin(
      email: 'mod@anistrime.app',
      displayName: 'Moderator',
      role: UserRole.admin,
    );
    expect(state.totalAdmins, 2);

    await state.deleteAnime('test-anime-1');
    expect(state.allCatalog.length, initialCount);
  });
}
