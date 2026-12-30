import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/seed_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/anistrime_theme.dart';
import '../../widgets/artwork_image.dart';
import 'auto_import_screen.dart';

class AnimeEditorScreen extends StatefulWidget {
  final AnimeItem? existingItem;
  final bool isNewPrefill;

  const AnimeEditorScreen({
    super.key,
    this.existingItem,
    this.isNewPrefill = false,
  });

  @override
  State<AnimeEditorScreen> createState() => _AnimeEditorScreenState();
}

class _AnimeEditorScreenState extends State<AnimeEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late AnimeType _type;
  late TextEditingController _titleCtrl;
  late TextEditingController _subtitleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _posterCtrl;
  late TextEditingController _bannerCtrl;
  late TextEditingController _yearCtrl;
  late TextEditingController _ratingCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _studioCtrl;
  late TextEditingController _movieMp4Ctrl;
  late TextEditingController _movieSecCtrl;
  late TextEditingController _movieSecLabelCtrl;

  String _maturity = 'TV-14';
  String _airingStatus = 'Ongoing';
  StreamSourceType _movieSecType = StreamSourceType.auto;
  List<String> _genres = [];
  bool _isPublished = true;
  bool _isFeaturedHero = false;
  bool _isTrending = false;
  int? _top10Rank;
  List<Episode> _episodes = [];

  @override
  void initState() {
    super.initState();
    final e = widget.existingItem;
    _type = e?.type ?? AnimeType.series;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _subtitleCtrl = TextEditingController(text: e?.subtitle ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _posterCtrl = TextEditingController(
      text: e?.posterUrl ?? 'assets/images/poster_neon_ronin.jpg',
    );
    _bannerCtrl = TextEditingController(
      text: e?.bannerUrl ?? 'assets/images/banner_neon_ronin.jpg',
    );
    _yearCtrl = TextEditingController(text: '${e?.year ?? 2026}');
    _ratingCtrl = TextEditingController(
      text: e != null ? e.rating.toStringAsFixed(1) : '9.0',
    );
    _durationCtrl = TextEditingController(
      text: e?.durationLabel ?? (_type == AnimeType.movie ? '1h 52m' : '24m/ep'),
    );
    _studioCtrl = TextEditingController(text: e?.studio ?? 'AniStrime Studios');
    _movieMp4Ctrl = TextEditingController(text: e?.movieMp4Url ?? '');
    _movieSecCtrl = TextEditingController(text: e?.movieSecondaryUrl ?? '');
    _movieSecLabelCtrl = TextEditingController(
      text: e?.movieSecondaryLabel ?? 'Server 2 (Backup)',
    );
    _maturity = e?.maturityRating ?? 'TV-14';
    _airingStatus = e?.airingStatus ?? 'Ongoing';
    _movieSecType = e?.movieSecondaryType ?? StreamSourceType.auto;
    _genres = e != null ? [...e.genres] : ['Action', 'Fantasy'];
    _isPublished = e?.isPublished ?? true;
    _isFeaturedHero = e?.isFeaturedHero ?? false;
    _isTrending = e?.isTrending ?? false;
    _top10Rank = e?.top10Rank;
    _episodes = e != null ? [...e.episodes] : [];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _descCtrl.dispose();
    _posterCtrl.dispose();
    _bannerCtrl.dispose();
    _yearCtrl.dispose();
    _ratingCtrl.dispose();
    _durationCtrl.dispose();
    _studioCtrl.dispose();
    _movieMp4Ctrl.dispose();
    _movieSecCtrl.dispose();
    _movieSecLabelCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AppState>();
    final now = DateTime.now();
    final isNew = widget.existingItem == null || widget.isNewPrefill;
    final id =
        widget.existingItem?.id ??
        '${_titleCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}-${now.millisecondsSinceEpoch}';

    final item = AnimeItem(
      id: id,
      title: _titleCtrl.text.trim(),
      subtitle: _subtitleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      type: _type,
      posterUrl: _posterCtrl.text.trim(),
      bannerUrl: _bannerCtrl.text.trim().isEmpty
          ? _posterCtrl.text.trim()
          : _bannerCtrl.text.trim(),
      year: int.tryParse(_yearCtrl.text.trim()) ?? 2026,
      rating: (double.tryParse(_ratingCtrl.text.trim()) ?? 8.5).clamp(1.0, 10.0),
      maturityRating: _maturity,
      durationLabel: _durationCtrl.text.trim(),
      studio: _studioCtrl.text.trim(),
      airingStatus: _airingStatus,
      genres: _genres.isEmpty ? ['Action'] : _genres,
      isPublished: _isPublished,
      isFeaturedHero: _isFeaturedHero,
      isTrending: _isTrending,
      top10Rank: _top10Rank,
      views: widget.existingItem?.views ?? 0,
      saves: widget.existingItem?.saves ?? 0,
      movieMp4Url: _movieMp4Ctrl.text.trim(),
      movieSecondaryUrl: _movieSecCtrl.text.trim(),
      movieSecondaryLabel: _movieSecLabelCtrl.text.trim().isEmpty
          ? 'Server 2'
          : _movieSecLabelCtrl.text.trim(),
      movieSecondaryType: _movieSecType,
      episodes: _type == AnimeType.series ? _episodes : const [],
      createdAt: widget.existingItem?.createdAt ?? now,
      updatedAt: now,
    );

    await state.upsertAnime(item, isNew: isNew);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNew
              ? 'Added "${item.title}" to AniStrime!'
              : 'Updated "${item.title}"!',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  void _pickBundledArt({required bool isBanner}) {
    final map = isBanner
        ? AniSeedData.bundledBanners
        : AniSeedData.bundledPosters;
    showModalBottomSheet(
      context: context,
      backgroundColor: AniColors.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBanner ? 'Choose Bundled Banner' : 'Choose Bundled Poster',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: isBanner ? 110 : 150,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: map.entries.map((entry) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isBanner) {
                            _bannerCtrl.text = entry.value;
                          } else {
                            _posterCtrl.text = entry.value;
                          }
                        });
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        width: isBanner ? 160 : 96,
                        margin: const EdgeInsets.only(right: 10),
                        child: Column(
                          children: [
                            Expanded(
                              child: ArtworkImage(
                                path: entry.value,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEpisodeDialog({Episode? existing, int? index}) {
    final seasonCtrl = TextEditingController(
      text: '${existing?.seasonNumber ?? 1}',
    );
    final epNumCtrl = TextEditingController(
      text: '${existing?.episodeNumber ?? (_episodes.length + 1)}',
    );
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final durCtrl = TextEditingController(
      text: '${existing?.durationMinutes ?? 24}',
    );
    final thumbCtrl = TextEditingController(
      text: existing?.thumbnailUrl ?? _bannerCtrl.text,
    );
    final mp4Ctrl = TextEditingController(text: existing?.mp4Url ?? '');
    final secCtrl = TextEditingController(text: existing?.secondaryUrl ?? '');
    final secLabelCtrl = TextEditingController(
      text: existing?.secondaryLabel ?? 'Server 2 (Backup)',
    );
    StreamSourceType secType = existing?.secondaryType ?? StreamSourceType.auto;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Episode' : 'Edit Episode'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: seasonCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Season'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: epNumCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Ep #'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: durCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Min'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Episode Title *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Episode Description',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: thumbCtrl,
                  decoration: const InputDecoration(labelText: 'Thumbnail URL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: mp4Ctrl,
                  decoration: const InputDecoration(
                    labelText: 'Primary MP4 Stream URL *',
                    hintText: 'https://.../episode1.mp4',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: secCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Secondary Stream Link (optional)',
                    hintText: 'HLS .m3u8, MP4 mirror, or embed link',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: secLabelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Server 2 Label',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<StreamSourceType>(
                  initialValue: secType,
                  decoration: const InputDecoration(
                    labelText: 'Server 2 Stream Type',
                  ),
                  dropdownColor: AniColors.card,
                  items: const [
                    DropdownMenuItem(
                      value: StreamSourceType.auto,
                      child: Text('Auto-detect'),
                    ),
                    DropdownMenuItem(
                      value: StreamSourceType.mp4,
                      child: Text('MP4 Direct'),
                    ),
                    DropdownMenuItem(
                      value: StreamSourceType.hls,
                      child: Text('HLS (.m3u8)'),
                    ),
                    DropdownMenuItem(
                      value: StreamSourceType.embed,
                      child: Text('Embed / WebView'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setS(() => secType = v);
                  },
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
                backgroundColor: AniColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final ep = Episode(
                  id:
                      existing?.id ??
                      'ep_${DateTime.now().microsecondsSinceEpoch}',
                  seasonNumber: int.tryParse(seasonCtrl.text) ?? 1,
                  episodeNumber:
                      int.tryParse(epNumCtrl.text) ?? (_episodes.length + 1),
                  title: titleCtrl.text.trim().isEmpty
                      ? 'Episode ${epNumCtrl.text}'
                      : titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  durationMinutes: int.tryParse(durCtrl.text) ?? 24,
                  thumbnailUrl: thumbCtrl.text.trim(),
                  mp4Url: mp4Ctrl.text.trim(),
                  secondaryUrl: secCtrl.text.trim(),
                  secondaryLabel: secLabelCtrl.text.trim().isEmpty
                      ? 'Server 2'
                      : secLabelCtrl.text.trim(),
                  secondaryType: secType,
                  views: existing?.views ?? 0,
                );
                setState(() {
                  if (index != null) {
                    _episodes[index] = ep;
                  } else {
                    _episodes.add(ep);
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save Episode'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null && !widget.isNewPrefill;
    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        backgroundColor: AniColors.surface,
        title: Text(isEdit ? 'Edit Anime Card' : 'Create Anime Card'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'SAVE',
              style: TextStyle(
                color: AniColors.red,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
          children: [
            // Auto-Fill from AniList + TMDB APIs
            SizedBox(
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
                  'Auto-Fill from AniList + TMDB Poster',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                onPressed: () async {
                  final picked = await Navigator.of(context).push<AnimeItem>(
                    MaterialPageRoute(
                      builder: (_) => const AutoImportScreen(returnResult: true),
                    ),
                  );
                  if (picked == null || !mounted) return;
                  setState(() {
                    _type = picked.type;
                    _titleCtrl.text = picked.title;
                    _subtitleCtrl.text = picked.subtitle;
                    _descCtrl.text = picked.description;
                    _posterCtrl.text = picked.posterUrl;
                    _bannerCtrl.text = picked.bannerUrl;
                    _yearCtrl.text = '${picked.year}';
                    _ratingCtrl.text = picked.rating.toStringAsFixed(1);
                    _durationCtrl.text = picked.durationLabel;
                    _studioCtrl.text = picked.studio;
                    _maturity = picked.maturityRating;
                    _airingStatus = picked.airingStatus;
                    _genres = [...picked.genres];
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Auto-filled "${picked.title}" with TMDB poster & AniList details!',
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            // Live Card Preview
            const Text(
              'Live Card Preview',
              style: TextStyle(
                color: AniColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AniColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AniColors.border),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    height: 120,
                    child: ArtworkImage(
                      path: _posterCtrl.text,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 120,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ArtworkImage(
                            path: _bannerCtrl.text.isNotEmpty
                                ? _bannerCtrl.text
                                : _posterCtrl.text,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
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
                                  _titleCtrl.text.isEmpty
                                      ? 'Your Anime Title'
                                      : _titleCtrl.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '${_type == AnimeType.movie ? "MOVIE" : "SERIES"} • ${_yearCtrl.text} • $_maturity',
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
            ),

            const SizedBox(height: 18),
            // Type Selector
            SegmentedButton<AnimeType>(
              segments: const [
                ButtonSegment(
                  value: AnimeType.series,
                  icon: Icon(Icons.tv_rounded),
                  label: Text('Anime Series'),
                ),
                ButtonSegment(
                  value: AnimeType.movie,
                  icon: Icon(Icons.movie_rounded),
                  label: Text('Anime Movie'),
                ),
              ],
              selected: {_type},
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AniColors.red;
                  }
                  return AniColors.card;
                }),
                foregroundColor: WidgetStateProperty.all(Colors.white),
              ),
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Title *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _subtitleCtrl,
              decoration: const InputDecoration(
                labelText: 'Subtitle / Japanese Name',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Synopsis / Story'),
            ),

            const SizedBox(height: 16),
            // Artwork URLs + Preset & TMDB Pickers
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _posterCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Poster URL / Asset (2:3)',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: 'Fetch HD poster from TMDB',
                  style: IconButton.styleFrom(
                    backgroundColor: AniColors.emerald.withValues(alpha: 0.2),
                    foregroundColor: AniColors.emerald,
                  ),
                  onPressed: () => showTmdbPosterPicker(
                    context: context,
                    initialQuery: _titleCtrl.text.trim(),
                    onPicked: (art) {
                      setState(() {
                        if (art.posterUrl.isNotEmpty) {
                          _posterCtrl.text = art.posterUrl;
                        }
                        if (art.backdropUrl.isNotEmpty) {
                          _bannerCtrl.text = art.backdropUrl;
                        }
                      });
                    },
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  tooltip: 'Pick built-in poster',
                  onPressed: () => _pickBundledArt(isBanner: false),
                  icon: const Icon(Icons.photo_library_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _bannerCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Banner URL / Asset (16:9)',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: 'Fetch HD backdrop from TMDB',
                  style: IconButton.styleFrom(
                    backgroundColor: AniColors.emerald.withValues(alpha: 0.2),
                    foregroundColor: AniColors.emerald,
                  ),
                  onPressed: () => showTmdbPosterPicker(
                    context: context,
                    initialQuery: _titleCtrl.text.trim(),
                    onPicked: (art) {
                      setState(() {
                        if (art.backdropUrl.isNotEmpty) {
                          _bannerCtrl.text = art.backdropUrl;
                        }
                        if (art.posterUrl.isNotEmpty &&
                            _posterCtrl.text.trim().isEmpty) {
                          _posterCtrl.text = art.posterUrl;
                        }
                      });
                    },
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  tooltip: 'Pick built-in banner',
                  onPressed: () => _pickBundledArt(isBanner: true),
                  icon: const Icon(Icons.wallpaper_rounded),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _yearCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Year'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _ratingCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Rating (1-10)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _maturity,
                    decoration: const InputDecoration(labelText: 'Rated'),
                    dropdownColor: AniColors.card,
                    items: const ['G', 'PG', 'PG-13', 'TV-14', 'TV-MA', '18+']
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _maturity = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationCtrl,
                    decoration: const InputDecoration(labelText: 'Duration'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _studioCtrl,
                    decoration: const InputDecoration(labelText: 'Studio'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _airingStatus,
              decoration: const InputDecoration(labelText: 'Airing Status'),
              dropdownColor: AniColors.card,
              items: const ['Ongoing', 'Completed', 'Upcoming']
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _airingStatus = v);
              },
            ),

            const SizedBox(height: 16),
            const Text(
              'Genres',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: AniSeedData.allGenres.map((g) {
                final selected = _genres.contains(g);
                return FilterChip(
                  label: Text(g),
                  selected: selected,
                  selectedColor: AniColors.red,
                  backgroundColor: AniColors.card,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _genres.add(g);
                    } else {
                      _genres.remove(g);
                    }
                  }),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AniColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AniColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Publish Immediately'),
                    subtitle: const Text('Turn off to save as hidden draft'),
                    activeThumbColor: AniColors.emerald,
                    value: _isPublished,
                    onChanged: (v) => setState(() => _isPublished = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Feature on Hero Banner'),
                    subtitle: const Text('Show at top of Netflix Home screen'),
                    activeThumbColor: AniColors.red,
                    value: _isFeaturedHero,
                    onChanged: (v) => setState(() => _isFeaturedHero = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show in Trending Now'),
                    activeThumbColor: AniColors.gold,
                    value: _isTrending,
                    onChanged: (v) => setState(() => _isTrending = v),
                  ),
                  DropdownButtonFormField<int?>(
                    initialValue: _top10Rank,
                    decoration: const InputDecoration(
                      labelText: 'Top 10 Rank Badge',
                    ),
                    dropdownColor: AniColors.card,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('None')),
                      ...List.generate(
                        10,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('Top #${i + 1}'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _top10Rank = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            // Streaming Links Section
            if (_type == AnimeType.movie) ...[
              const Text(
                'Movie Streaming Links',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AniColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AniColors.border),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _movieMp4Ctrl,
                      decoration: const InputDecoration(
                        labelText: 'Primary MP4 Direct Link',
                        hintText: 'https://example.com/movie.mp4',
                        prefixIcon: Icon(
                          Icons.play_circle_outline_rounded,
                          color: AniColors.emerald,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _movieSecCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Secondary Stream Link (Server 2)',
                        hintText: 'Backup MP4, HLS (.m3u8), or embed link',
                        prefixIcon: Icon(
                          Icons.swap_horiz_rounded,
                          color: AniColors.cyan,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _movieSecLabelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Server 2 Label',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<StreamSourceType>(
                      initialValue: _movieSecType,
                      decoration: const InputDecoration(
                        labelText: 'Server 2 Type',
                      ),
                      dropdownColor: AniColors.card,
                      items: const [
                        DropdownMenuItem(
                          value: StreamSourceType.auto,
                          child: Text('Auto-detect'),
                        ),
                        DropdownMenuItem(
                          value: StreamSourceType.mp4,
                          child: Text('Direct MP4'),
                        ),
                        DropdownMenuItem(
                          value: StreamSourceType.hls,
                          child: Text('HLS (.m3u8)'),
                        ),
                        DropdownMenuItem(
                          value: StreamSourceType.embed,
                          child: Text('Web Embed / Custom Link'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _movieSecType = v);
                      },
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Episodes (MP4 + Server 2 Links)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AniColors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showEpisodeDialog(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Episode'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_episodes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AniColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AniColors.border),
                  ),
                  child: const Text(
                    'No episodes added yet. Tap "Add Episode" to attach MP4 and Server 2 streaming links.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AniColors.textSecondary),
                  ),
                )
              else
                ..._episodes.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final ep = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AniColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AniColors.border),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AniColors.red,
                        child: Text(
                          '${ep.episodeNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: Text(
                        'S${ep.seasonNumber}E${ep.episodeNumber}: ${ep.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${ep.durationMinutes}m • MP4${ep.secondaryUrl.isNotEmpty ? " + ${ep.secondaryLabel}" : ""}',
                        style: const TextStyle(
                          color: AniColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: AniColors.cyan,
                              size: 20,
                            ),
                            onPressed: () =>
                                _showEpisodeDialog(existing: ep, index: idx),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AniColors.red,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _episodes.removeAt(idx)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],

            const SizedBox(height: 24),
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
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  isEdit ? 'Save Changes' : 'Create & Save Card',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
