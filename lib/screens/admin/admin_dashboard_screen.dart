import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/seed_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/anistrime_theme.dart';
import '../../widgets/artwork_image.dart';
import 'anime_editor_screen.dart';
import 'auto_import_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String _contentFilter = 'all';
  String _contentSearch = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // Hard guard: only Owner or authorized Admins may open this dashboard
    if (!state.canAccessAdminPanel) {
      return Scaffold(
        backgroundColor: AniColors.bg,
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, color: AniColors.red, size: 54),
                SizedBox(height: 12),
                Text(
                  'Owner & Admin Only',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'Sign in with the owner Google account or an approved admin email to access this dashboard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AniColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        backgroundColor: AniColors.surface,
        title: Row(
          children: [
            Icon(
              state.isOwner
                  ? Icons.workspace_premium_rounded
                  : Icons.admin_panel_settings_rounded,
              color: state.isOwner ? AniColors.gold : AniColors.red,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(state.isOwner ? 'Owner Dashboard' : 'Admin Panel'),
          ],
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: state.isOwner ? AniColors.gold : AniColors.red,
          labelColor: Colors.white,
          unselectedLabelColor: AniColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.analytics_outlined, size: 20), text: 'Analytics'),
            Tab(icon: Icon(Icons.video_library_outlined, size: 20), text: 'Content'),
            Tab(icon: Icon(Icons.people_outline_rounded, size: 20), text: 'Admins'),
            Tab(icon: Icon(Icons.tune_rounded, size: 20), text: 'Settings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildAnalyticsTab(state),
          _buildContentTab(state),
          _buildAdminsTab(state),
          _buildSettingsTab(state),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AniColors.red,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Anime / Movie',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AnimeEditorScreen()),
        ),
      ),
    );
  }

  // ==================== TAB 1: ANALYTICS ====================
  Widget _buildAnalyticsTab(AppState state) {
    final compact = NumberFormat.compact();
    final published = state.publishedCatalog.length;
    final drafts = state.draftCatalog.length;
    final movies = state.movieList.length;
    final series = state.seriesList.length;
    final weekly = state.weeklyViews;
    final maxWeekly = weekly.fold(1, (m, v) => v > m ? v : m);

    final topTitles = [...state.allCatalog]
      ..sort((a, b) => b.views.compareTo(a.views));

    final genreCounts = <String, int>{};
    for (final item in state.allCatalog) {
      for (final g in item.genres) {
        genreCounts[g] = (genreCounts[g] ?? 0) + 1;
      }
    }
    final topGenres = genreCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        // KPI Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _kpiCard(
              'Total Views',
              compact.format(state.totalViews),
              'Across all titles',
              Icons.visibility_rounded,
              AniColors.red,
            ),
            _kpiCard(
              'Published',
              '$published',
              '$drafts drafts pending',
              Icons.public_rounded,
              AniColors.emerald,
            ),
            _kpiCard(
              'Movies / Series',
              '$movies / $series',
              '${state.totalEpisodes} total episodes',
              Icons.movie_filter_rounded,
              AniColors.cyan,
            ),
            _kpiCard(
              'Watchlist Saves',
              compact.format(state.totalSaves),
              '${state.registeredUsers.length} users • ${state.totalAdmins} staff',
              Icons.bookmark_rounded,
              AniColors.gold,
            ),
          ],
        ),

        const SizedBox(height: 18),
        // 7-Day Views Bar Chart
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: AniColors.red, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '7-Day Streaming Views',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 150,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(weekly.length, (i) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'Today'];
                    final frac = weekly[i] / maxWeekly;
                    final isToday = i == weekly.length - 1;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            compact.format(weekly[i]),
                            style: TextStyle(
                              color: isToday
                                  ? Colors.white
                                  : AniColors.textMuted,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: (frac * 104).clamp(8.0, 104.0),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: isToday
                                    ? [AniColors.red, const Color(0xFF7F0008)]
                                    : [
                                        AniColors.cardHover,
                                        AniColors.border,
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            days[i],
                            style: TextStyle(
                              color: isToday
                                  ? AniColors.red
                                  : AniColors.textSecondary,
                              fontSize: 10,
                              fontWeight: isToday
                                  ? FontWeight.w900
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        // Top Performing Titles
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Top Performing Anime',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ...topTitles.take(5).map((item) {
                final topMax = topTitles.first.views > 0
                    ? topTitles.first.views
                    : 1;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 34,
                            height: 46,
                            child: ArtworkImage(
                              path: item.posterUrl,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: item.views / topMax,
                                    minHeight: 6,
                                    backgroundColor: AniColors.card,
                                    color: item.isPublished
                                        ? AniColors.red
                                        : AniColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                compact.format(item.views),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${item.saves} saves',
                                style: const TextStyle(
                                  color: AniColors.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 18),
        // Genre Distribution
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Catalog Genre Breakdown',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: topGenres
                    .take(8)
                    .map(
                      (e) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AniColors.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AniColors.border),
                        ),
                        child: Text(
                          '${e.key} (${e.value})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        // Activity Log
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent Activity Log',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...state.logs.take(8).map(
                (log) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        _logIcon(log.category),
                        size: 18,
                        color: _logColor(log.category),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${log.action}: ${log.target}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${log.actorEmail} • ${DateFormat('MMM d, h:mm a').format(log.timestamp)}',
                              style: const TextStyle(
                                color: AniColors.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpiCard(
    String title,
    String value,
    String sub,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AniColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AniColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AniColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AniColors.textMuted, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  IconData _logIcon(String cat) {
    switch (cat) {
      case 'publish':
        return Icons.public_rounded;
      case 'delete':
        return Icons.delete_outline_rounded;
      case 'create':
        return Icons.add_circle_outline_rounded;
      case 'admin':
        return Icons.shield_outlined;
      default:
        return Icons.login_rounded;
    }
  }

  Color _logColor(String cat) {
    switch (cat) {
      case 'publish':
        return AniColors.emerald;
      case 'delete':
        return AniColors.red;
      case 'create':
        return AniColors.cyan;
      case 'admin':
        return AniColors.gold;
      default:
        return AniColors.textSecondary;
    }
  }

  // ==================== TAB 2: CONTENT MANAGER ====================
  Widget _buildContentTab(AppState state) {
    var list = state.allCatalog.where((item) {
      if (_contentFilter == 'published' && !item.isPublished) return false;
      if (_contentFilter == 'draft' && item.isPublished) return false;
      if (_contentFilter == 'series' && item.type != AnimeType.series) {
        return false;
      }
      if (_contentFilter == 'movies' && item.type != AnimeType.movie) {
        return false;
      }
      if (_contentSearch.isNotEmpty &&
          !item.title.toLowerCase().contains(_contentSearch.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F1600),
                foregroundColor: AniColors.gold,
                side: const BorderSide(color: AniColors.gold, width: 1.2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_rounded, size: 20),
              label: const Text(
                'Auto-Import by Name (AniList + TMDB)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AutoImportScreen()),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _contentSearch = v),
            decoration: const InputDecoration(
              hintText: 'Filter anime or movies...',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              _cChip('All (${state.allCatalog.length})', 'all'),
              _cChip('Published', 'published'),
              _cChip('Drafts (${state.draftCatalog.length})', 'draft'),
              _cChip('Series', 'series'),
              _cChip('Movies', 'movies'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, idx) {
              final item = list[idx];
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AniColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AniColors.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      height: 86,
                      child: ArtworkImage(
                        path: item.posterUrl,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.type == AnimeType.movie ? "Movie" : "${item.episodes.length} eps"} • ${item.year} • ${NumberFormat.compact().format(item.views)} views',
                            style: const TextStyle(
                              color: AniColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              _miniPill(
                                item.isPublished ? 'PUBLISHED' : 'DRAFT',
                                item.isPublished
                                    ? AniColors.emerald
                                    : AniColors.gold,
                              ),
                              if (item.isFeaturedHero)
                                _miniPill('HERO', AniColors.red),
                              if (item.top10Rank != null)
                                _miniPill('#${item.top10Rank}', Colors.white),
                              _miniPill('MP4', AniColors.cyan),
                              if (item.hasSecondaryLink)
                                _miniPill('S2', Colors.purpleAccent),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              // Publish toggle
                              Transform.scale(
                                scale: 0.78,
                                child: Switch(
                                  value: item.isPublished,
                                  activeThumbColor: AniColors.emerald,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (_) =>
                                      state.togglePublish(item.id),
                                ),
                              ),
                              Text(
                                item.isPublished ? 'Live' : 'Hidden',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AniColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Edit card & links',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: AniColors.cyan,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AnimeEditorScreen(existingItem: item),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AniColors.red,
                                  size: 20,
                                ),
                                onPressed: () => _confirmDelete(state, item),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cChip(String label, String key) {
    final active = _contentFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _contentFilter = key),
        selectedColor: AniColors.red,
        backgroundColor: AniColors.card,
        labelStyle: TextStyle(
          color: active ? Colors.white : AniColors.textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _miniPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 0.7),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  void _confirmDelete(AppState state, AnimeItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Title?'),
        content: Text(
          'Permanently delete "${item.title}" and all its episodes from AniStrime?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AniColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              state.deleteAnime(item.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Deleted ${item.title}')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 3: ADMINS & ROLES ====================
  Widget _buildAdminsTab(AppState state) {
    final staff = state.registeredUsers.where((u) => u.isAdminOrOwner).toList();
    final members = state.registeredUsers
        .where((u) => !u.isAdminOrOwner)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        if (state.isOwner)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAddAdminDialog(state),
              style: ElevatedButton.styleFrom(
                backgroundColor: AniColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text(
                'Set New Admin by Email',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AniColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AniColors.border),
            ),
            child: const Text(
              'Only the Owner (kf5961000@gmail.com) can add or remove Admin accounts.',
              style: TextStyle(color: AniColors.textSecondary, fontSize: 12),
            ),
          ),

        const SizedBox(height: 18),
        const Text(
          'Owner & Admin Team',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...staff.map((u) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AniColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: u.isOwner
                    ? AniColors.gold.withValues(alpha: 0.65)
                    : AniColors.border,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: u.isOwner ? AniColors.gold : AniColors.red,
                  child: Icon(
                    u.isOwner
                        ? Icons.workspace_premium_rounded
                        : Icons.shield_rounded,
                    color: u.isOwner ? Colors.black : Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        u.email,
                        style: const TextStyle(
                          color: AniColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        children: [
                          _miniPill(
                            u.roleLabel,
                            u.isOwner ? AniColors.gold : AniColors.red,
                          ),
                          if (u.canPublish)
                            _miniPill('PUBLISH', AniColors.emerald),
                          if (u.canDelete) _miniPill('DELETE', AniColors.cyan),
                          if (u.canViewAnalytics)
                            _miniPill('ANALYTICS', Colors.purpleAccent),
                        ],
                      ),
                    ],
                  ),
                ),
                if (state.isOwner && !u.isOwner)
                  IconButton(
                    tooltip: 'Revoke admin',
                    icon: const Icon(
                      Icons.remove_circle_outline_rounded,
                      color: AniColors.red,
                    ),
                    onPressed: () => state.removeAdmin(u.email),
                  )
                else if (u.isOwner)
                  const Tooltip(
                    message: 'Primary Owner (Locked)',
                    child: Icon(Icons.lock_rounded, color: AniColors.gold),
                  ),
              ],
            ),
          );
        }),

        if (members.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text(
            'Registered Viewers',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...members.map(
            (u) => ListTile(
              tileColor: AniColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: CircleAvatar(
                backgroundColor: AniColors.cardHover,
                child: Text(
                  u.displayName.isNotEmpty
                      ? u.displayName[0].toUpperCase()
                      : 'U',
                ),
              ),
              title: Text(u.displayName),
              subtitle: Text(
                u.email,
                style: const TextStyle(color: AniColors.textSecondary),
              ),
              trailing: state.isOwner
                  ? TextButton(
                      onPressed: () => state.addOrUpdateAdmin(
                        email: u.email,
                        displayName: u.displayName,
                        role: UserRole.admin,
                      ),
                      child: const Text(
                        'Make Admin',
                        style: TextStyle(
                          color: AniColors.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ],
    );
  }

  void _showAddAdminDialog(AppState state) {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    UserRole role = UserRole.admin;
    bool canPublish = true;
    bool canDelete = true;
    bool canAnalytics = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add / Set Admin'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Admin Google Email',
                    hintText: 'friend@gmail.com',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  dropdownColor: AniColors.card,
                  items: const [
                    DropdownMenuItem(
                      value: UserRole.admin,
                      child: Text('Admin (Full Control)'),
                    ),
                    DropdownMenuItem(
                      value: UserRole.editor,
                      child: Text('Content Editor'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setS(() => role = v);
                  },
                ),
                CheckboxListTile(
                  value: canPublish,
                  title: const Text('Can Publish / Unpublish'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setS(() => canPublish = v ?? true),
                ),
                CheckboxListTile(
                  value: canDelete,
                  title: const Text('Can Delete Titles'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setS(() => canDelete = v ?? false),
                ),
                CheckboxListTile(
                  value: canAnalytics,
                  title: const Text('Can View Analytics'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setS(() => canAnalytics = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AniColors.gold,
                foregroundColor: Colors.black,
              ),
              onPressed: () async {
                final email = emailCtrl.text.trim();
                if (email.isEmpty || !email.contains('@')) return;
                await state.addOrUpdateAdmin(
                  email: email,
                  displayName: nameCtrl.text,
                  role: role,
                  canPublish: canPublish,
                  canDelete: canDelete,
                  canViewAnalytics: canAnalytics,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Admin access saved for $email')),
                );
              },
              child: const Text('Save Admin'),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== TAB 4: SETTINGS & BACKUP ====================
  Widget _buildSettingsTab(AppState state) {
    final s = state.settings;
    final labelCtrl = TextEditingController(text: s.secondaryServerLabel);
    final bannerCtrl = TextEditingController(text: s.announcementBanner);
    final tmdbCtrl = TextEditingController(text: s.tmdbApiKey);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        const Text(
          'Dual Streaming Server Config',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable Secondary Stream Slot'),
                subtitle: const Text(
                  'Allows a second mirror link alongside MP4 in every anime & movie',
                ),
                activeThumbColor: AniColors.cyan,
                value: s.secondaryServerEnabled,
                onChanged: (v) =>
                    state.updateSettings(s.copyWith(secondaryServerEnabled: v)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Server 2 Display Label',
                  hintText: 'e.g. Server 2 (HD Mirror)',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<StreamSourceType>(
                initialValue: s.secondaryServerDefaultType,
                decoration: const InputDecoration(
                  labelText: 'Default Server 2 Link Type',
                ),
                dropdownColor: AniColors.card,
                items: const [
                  DropdownMenuItem(
                    value: StreamSourceType.auto,
                    child: Text('Auto-detect (.mp4 / .m3u8 / Embed)'),
                  ),
                  DropdownMenuItem(
                    value: StreamSourceType.mp4,
                    child: Text('Direct MP4 Stream'),
                  ),
                  DropdownMenuItem(
                    value: StreamSourceType.hls,
                    child: Text('HLS (.m3u8) Stream'),
                  ),
                  DropdownMenuItem(
                    value: StreamSourceType.embed,
                    child: Text('Web Embed / Custom Link (WebView)'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    state.updateSettings(
                      s.copyWith(secondaryServerDefaultType: v),
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bannerCtrl,
                decoration: const InputDecoration(
                  labelText: 'Home Announcement Banner (optional)',
                  hintText: 'e.g. New episodes every Friday at 8 PM IST!',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tmdbCtrl,
                decoration: const InputDecoration(
                  labelText: 'TMDB API Key (HD Posters & Backdrops)',
                  hintText: 'Your TMDB v3 API key',
                  prefixIcon: Icon(
                    Icons.image_search_rounded,
                    color: AniColors.emerald,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Maintenance Mode'),
                subtitle: const Text(
                  'Shows maintenance screen to viewers (Owner/Admins bypass)',
                ),
                activeThumbColor: AniColors.red,
                value: s.maintenanceMode,
                onChanged: (v) =>
                    state.updateSettings(s.copyWith(maintenanceMode: v)),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AniColors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    state.updateSettings(
                      s.copyWith(
                        secondaryServerLabel: labelCtrl.text.trim().isEmpty
                            ? 'Server 2'
                            : labelCtrl.text.trim(),
                        announcementBanner: bannerCtrl.text.trim(),
                        tmdbApiKey: tmdbCtrl.text.trim(),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Streaming & TMDB settings saved!'),
                      ),
                    );
                  },
                  child: const Text(
                    'Save Settings',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        const Text(
          'Catalog JSON Backup',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Export JSON'),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: state.exportCatalogJson()),
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Full catalog JSON copied to clipboard!'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('Import JSON'),
                onPressed: () => _showImportDialog(state),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),
        const Text(
          'Google Sign-In & Firebase Setup',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _copyRow('Owner Email', AniSeedData.ownerEmail),
              const Divider(height: 14),
              _copyRow('Package Name', AniSeedData.packageName),
              const Divider(height: 14),
              _copyRow('Release SHA-1', AniSeedData.releaseSha1),
              const Divider(height: 14),
              _copyRow('Release SHA-256', AniSeedData.releaseSha256),
            ],
          ),
        ),
      ],
    );
  }

  Widget _copyRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AniColors.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy_rounded, size: 18, color: AniColors.cyan),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: value));
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$label copied!')),
            );
          },
        ),
      ],
    );
  }

  void _showImportDialog(AppState state) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Catalog JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste AniStrime catalog backup JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AniColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final err = await state.importCatalogJson(ctrl.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Catalog imported successfully!'),
                ),
              );
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}
