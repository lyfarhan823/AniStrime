import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/metadata_service.dart';
import '../../state/app_state.dart';
import '../../theme/anistrime_theme.dart';
import '../../widgets/artwork_image.dart';
import 'anime_editor_screen.dart';

class AutoImportScreen extends StatefulWidget {
  /// When true, tapping "Apply to Editor" pops back with the enriched
  /// [AnimeItem] instead of pushing a second editor screen.
  final bool returnResult;

  const AutoImportScreen({super.key, this.returnResult = false});

  @override
  State<AutoImportScreen> createState() => _AutoImportScreenState();
}

class _AutoImportScreenState extends State<AutoImportScreen> {
  final _searchCtrl = TextEditingController();
  final _mp4Ctrl = TextEditingController();
  final _secCtrl = TextEditingController();

  bool _isSearching = false;
  bool _isEnriching = false;
  String? _error;
  List<AnimeSearchResult> _results = [];

  AnimeSearchResult? _selected;
  bool _publishNow = true;
  bool _featuredHero = false;
  bool _trending = false;

  static const _quickPicks = [
    'Solo Leveling',
    'Jujutsu Kaisen',
    'Attack on Titan',
    'Your Name',
    'Demon Slayer',
    'One Piece',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mp4Ctrl.dispose();
    _secCtrl.dispose();
    super.dispose();
  }

  Future<void> _search([String? overrideQuery]) async {
    final q = (overrideQuery ?? _searchCtrl.text).trim();
    if (overrideQuery != null) {
      _searchCtrl.text = overrideQuery;
    }
    if (q.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _error = null;
      _selected = null;
    });

    try {
      final list = await MetadataService.searchAniList(q);
      if (!mounted) return;
      setState(() {
        _results = list;
        _isSearching = false;
        if (list.isEmpty) {
          _error = 'No anime or movie found for "$q". Try another title.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _error = 'Search failed: $e';
      });
    }
  }

  Future<void> _selectAndFetchTmdb(AnimeSearchResult raw) async {
    final apiKey = context.read<AppState>().settings.tmdbApiKey;
    setState(() {
      _selected = raw;
      _isEnriching = true;
    });

    final enriched = await MetadataService.enrichWithTmdb(
      raw,
      apiKey: apiKey,
    );

    if (!mounted) return;
    setState(() {
      _selected = enriched;
      _isEnriching = false;
    });
  }

  Future<void> _pickAlternateTmdbPoster() async {
    final current = _selected;
    if (current == null) return;
    final apiKey = context.read<AppState>().settings.tmdbApiKey;

    showModalBottomSheet(
      context: context,
      backgroundColor: AniColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _TmdbPosterPickerSheet(
        initialQuery: current.title,
        apiKey: apiKey,
        preferMovie: current.isMovie,
        onPicked: (art) {
          setState(() {
            _selected = current.copyWith(
              tmdbPosterUrl: art.posterUrl.isNotEmpty
                  ? art.posterUrl
                  : current.tmdbPosterUrl,
              tmdbBackdropUrl: art.backdropUrl.isNotEmpty
                  ? art.backdropUrl
                  : current.tmdbBackdropUrl,
              posterFromTmdb: art.posterUrl.isNotEmpty || current.posterFromTmdb,
              bannerFromTmdb:
                  art.backdropUrl.isNotEmpty || current.bannerFromTmdb,
            );
          });
        },
      ),
    );
  }

  AnimeItem _buildItemFromSelected() {
    final settings = context.read<AppState>().settings;
    return _selected!.toAnimeItem(
      isPublished: _publishNow,
      isFeaturedHero: _featuredHero,
      isTrending: _trending,
      mp4Url: _mp4Ctrl.text.trim(),
      secondaryUrl: _secCtrl.text.trim(),
      secondaryLabel: settings.secondaryServerLabel,
      secondaryType: settings.secondaryServerDefaultType,
    );
  }

  Future<void> _saveDirectly() async {
    if (_selected == null) return;
    final item = _buildItemFromSelected();
    await context.read<AppState>().upsertAnime(item, isNew: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Auto-created "${item.title}" with ${_selected!.posterFromTmdb ? "TMDB HD Poster" : "AniList Poster"}!',
        ),
      ),
    );
    Navigator.of(context).pop(item);
  }

  void _openInFullEditor() {
    if (_selected == null) return;
    final item = _buildItemFromSelected();
    if (widget.returnResult) {
      Navigator.of(context).pop(item);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AnimeEditorScreen(existingItem: item, isNewPrefill: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasKey =
        context.watch<AppState>().settings.tmdbApiKey.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        backgroundColor: AniColors.surface,
        title: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: AniColors.gold, size: 22),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Auto-Import (AniList + TMDB)',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: _selected != null
          ? _buildPreviewStep()
          : _buildSearchStep(hasKey),
    );
  }

  Widget _buildSearchStep(bool hasTmdbKey) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          color: AniColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        hintText: 'Anime ya movie ka naam search karein...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {
                                    _results = [];
                                    _error = null;
                                  });
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AniColors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isSearching ? null : () => _search(),
                    child: const Text(
                      'Search',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _sourceBadge('AniList API', AniColors.cyan),
                  _sourceBadge(
                    hasTmdbKey ? 'TMDB Posters ✓' : 'TMDB Key Missing',
                    hasTmdbKey ? AniColors.emerald : AniColors.gold,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickPicks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) => ActionChip(
                    label: Text(
                      _quickPicks[idx],
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    backgroundColor: AniColors.card,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _search(_quickPicks[idx]),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isSearching
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AniColors.red),
                      SizedBox(height: 12),
                      Text(
                        'Searching AniList database...',
                        style: TextStyle(color: AniColors.textSecondary),
                      ),
                    ],
                  ),
                )
              : _error != null && _results.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AniColors.textSecondary),
                    ),
                  ),
                )
              : _results.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: AniColors.red.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AniColors.red,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '1-Tap Auto Anime Card Builder',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Sirf anime ya movie ka naam search karein — details AniList se aur HD Poster + Banner automatically TMDB se fetch hoke card ban jayega!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AniColors.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: _results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final item = _results[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _selectAndFetchTmdb(item),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AniColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AniColors.border),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 58,
                              height: 84,
                              child: ArtworkImage(
                                path: item.anilistCoverUrl,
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
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${item.isMovie ? "MOVIE" : item.format} • ${item.year} • ★ ${item.rating.toStringAsFixed(1)}${item.episodeCount != null && !item.isMovie ? " • ${item.episodeCount} eps" : ""}',
                                    style: const TextStyle(
                                      color: AniColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.studio,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AniColors.cyan,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 4,
                                    children: item.genres
                                        .take(3)
                                        .map(
                                          (g) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AniColors.card,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              g,
                                              style: const TextStyle(
                                                fontSize: 9.5,
                                                color: AniColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: AniColors.red,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPreviewStep() {
    final item = _selected!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _selected = null),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Back to Search'),
            ),
            const Spacer(),
            if (_isEnriching)
              const Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AniColors.emerald,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Fetching TMDB Poster...',
                    style: TextStyle(
                      color: AniColors.emerald,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),

        // Auto-Built Card Preview (Poster + Hero Banner fetched from TMDB!)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isEnriching
                  ? AniColors.emerald
                  : AniColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 142,
                    child: ArtworkImage(
                      path: item.resolvedPosterUrl,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 142,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ArtworkImage(
                            path: item.resolvedBannerUrl,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.88),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 10,
                            right: 10,
                            bottom: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '${item.isMovie ? "MOVIE" : "SERIES"} • ${item.year} • ★ ${item.rating.toStringAsFixed(1)} • ${item.maturityRating}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _sourceBadge(
                    item.posterFromTmdb
                        ? 'Poster: TMDB HD ✓'
                        : 'Poster: AniList Fallback',
                    item.posterFromTmdb ? AniColors.emerald : AniColors.gold,
                  ),
                  _sourceBadge(
                    item.bannerFromTmdb
                        ? 'Banner: TMDB HD ✓'
                        : 'Banner: AniList Fallback',
                    item.bannerFromTmdb ? AniColors.emerald : AniColors.gold,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.photo_library_rounded, size: 15),
                    label: const Text(
                      'Swap TMDB Poster',
                      style: TextStyle(fontSize: 11),
                    ),
                    backgroundColor: AniColors.card,
                    visualDensity: VisualDensity.compact,
                    onPressed: _isEnriching ? null : _pickAlternateTmdbPoster,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AniColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AniColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.subtitle,
                style: const TextStyle(
                  color: AniColors.cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.description.isEmpty
                    ? 'No synopsis provided by AniList.'
                    : item.description,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AniColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Studio: ${item.studio}  •  Status: ${item.airingStatus}  •  Duration: ${item.durationLabel}',
                style: const TextStyle(
                  color: AniColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: item.genres
                    .map(
                      (g) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AniColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AniColors.border),
                        ),
                        child: Text(
                          g,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AniColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),

        if (!widget.returnResult) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AniColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AniColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Streaming Links (optional)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _mp4Ctrl,
                  decoration: InputDecoration(
                    labelText: item.isMovie
                        ? 'Movie MP4 Link'
                        : 'Episode 1 MP4 Link',
                    hintText: 'https://.../video.mp4',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _secCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Server 2 Link (Backup / HLS / Embed)',
                    hintText: 'https://... (add now or later)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Publish Immediately'),
                  activeThumbColor: AniColors.emerald,
                  value: _publishNow,
                  onChanged: (v) => setState(() => _publishNow = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Show in Trending Now'),
                  activeThumbColor: AniColors.gold,
                  value: _trending,
                  onChanged: (v) => setState(() => _trending = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Feature on Hero Banner'),
                  activeThumbColor: AniColors.red,
                  value: _featuredHero,
                  onChanged: (v) => setState(() => _featuredHero = v),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        if (!widget.returnResult)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AniColors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.bolt_rounded),
              label: const Text(
                'Create & Save Card with TMDB Poster',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
              ),
              onPressed: _isEnriching ? null : _saveDirectly,
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: AniColors.border),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(
              widget.returnResult
                  ? 'Apply All Details & TMDB Poster to Form'
                  : 'Open in Full Editor (Add More Episodes)',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: _isEnriching ? null : _openInFullEditor,
          ),
        ),
      ],
    );
  }

  Widget _sourceBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TmdbPosterPickerSheet extends StatefulWidget {
  final String initialQuery;
  final String apiKey;
  final bool? preferMovie;
  final ValueChanged<TmdbArtwork> onPicked;

  const _TmdbPosterPickerSheet({
    required this.initialQuery,
    required this.apiKey,
    this.preferMovie,
    required this.onPicked,
  });

  @override
  State<_TmdbPosterPickerSheet> createState() => _TmdbPosterPickerSheetState();
}

class _TmdbPosterPickerSheetState extends State<_TmdbPosterPickerSheet> {
  late final TextEditingController _ctrl;
  bool _loading = true;
  List<TmdbArtwork> _items = [];

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _fetch();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final res = await MetadataService.fetchTmdbArtworkList(
      _ctrl.text.trim(),
      apiKey: widget.apiKey,
      preferMovie: null, // Show both TV & Movie matches for maximum choice
    );
    if (!mounted) return;
    setState(() {
      _items = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pick TMDB Poster & Backdrop',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: (_) => _fetch(),
                      decoration: const InputDecoration(
                        hintText: 'Search TMDB title...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AniColors.red),
                    onPressed: _fetch,
                    icon: const Icon(Icons.search_rounded, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AniColors.red),
                      )
                    : _items.isEmpty
                    ? const Center(
                        child: Text(
                          'No TMDB posters found for this title.',
                          style: TextStyle(color: AniColors.textSecondary),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.62,
                            ),
                        itemCount: _items.length,
                        itemBuilder: (_, idx) {
                          final art = _items[idx];
                          return GestureDetector(
                            onTap: () {
                              widget.onPicked(art);
                              Navigator.pop(context);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ArtworkImage(
                                    path: art.posterUrl.isNotEmpty
                                        ? art.posterUrl
                                        : art.backdropUrl,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${art.title}${art.year != null ? " (${art.year})" : ""}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable helper to open the TMDB poster picker from AnimeEditorScreen.
Future<void> showTmdbPosterPicker({
  required BuildContext context,
  required String initialQuery,
  required ValueChanged<TmdbArtwork> onPicked,
}) async {
  final apiKey = context.read<AppState>().settings.tmdbApiKey;
  if (apiKey.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Set your TMDB API key in Admin Panel → Settings first.'),
      ),
    );
    return;
  }
  await showModalBottomSheet(
    context: context,
    backgroundColor: AniColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _TmdbPosterPickerSheet(
      initialQuery: initialQuery,
      apiKey: apiKey,
      onPicked: onPicked,
    ),
  );
}
