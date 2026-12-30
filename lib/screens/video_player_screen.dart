import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/anistrime_theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final AnimeItem anime;
  final Episode? episode;
  final int initialServerSlot; // 1 = MP4, 2 = Secondary

  const VideoPlayerScreen({
    super.key,
    required this.anime,
    this.episode,
    this.initialServerSlot = 1,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  Episode? _currentEpisode;
  int _activeServer = 1;
  bool _useWebView = false;
  bool _isFullscreen = true;
  bool _showControls = true;
  bool _isLoading = true;
  String? _errorMsg;
  double _playbackSpeed = 1.0;

  VideoPlayerController? _videoController;
  WebViewController? _webController;
  Timer? _hideTimer;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _currentEpisode =
        widget.episode ??
        (widget.anime.episodes.isNotEmpty ? widget.anime.episodes.first : null);
    _activeServer = widget.initialServerSlot;
    _applyOrientation(fullscreen: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordView();
      _initCurrentSource();
    });
  }

  void _recordView() {
    context.read<AppState>().recordView(
      widget.anime.id,
      episodeId: _currentEpisode?.id,
    );
  }

  String get _primaryUrl => widget.anime.type == AnimeType.movie
      ? widget.anime.movieMp4Url.trim()
      : (_currentEpisode?.mp4Url.trim() ?? '');

  String get _secondaryUrl => widget.anime.type == AnimeType.movie
      ? widget.anime.movieSecondaryUrl.trim()
      : (_currentEpisode?.secondaryUrl.trim() ?? '');

  String get _secondaryLabel => widget.anime.type == AnimeType.movie
      ? widget.anime.movieSecondaryLabel
      : (_currentEpisode?.secondaryLabel ?? 'Server 2');

  StreamSourceType get _secondaryType => widget.anime.type == AnimeType.movie
      ? widget.anime.movieSecondaryType
      : (_currentEpisode?.secondaryType ?? StreamSourceType.auto);

  String get _activeUrl {
    if (_activeServer == 2 && _secondaryUrl.isNotEmpty) return _secondaryUrl;
    return _primaryUrl.isNotEmpty ? _primaryUrl : _secondaryUrl;
  }

  bool _shouldUseWebViewFor(String url) {
    if (_activeServer != 2) return false;
    if (_secondaryType == StreamSourceType.embed) return true;
    if (_secondaryType == StreamSourceType.mp4 ||
        _secondaryType == StreamSourceType.hls) {
      return false;
    }
    final lower = url.toLowerCase();
    return !(lower.contains('.mp4') ||
        lower.contains('.m3u8') ||
        lower.contains('.webm'));
  }

  Future<void> _initCurrentSource() async {
    _disposePlayers();
    setState(() {
      _isLoading = true;
      _errorMsg = null;
      _showControls = true;
    });

    final url = _activeUrl;
    if (url.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMsg =
            'No streaming link set for this server yet. Add an MP4 or secondary link in the Admin Panel.';
      });
      return;
    }

    final isWeb = _shouldUseWebViewFor(url);
    _useWebView = isWeb;

    if (isWeb) {
      try {
        final ctrl = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.black)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (_) {
                if (mounted) setState(() => _isLoading = false);
              },
              onWebResourceError: (err) {
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                    _errorMsg = 'Embed error: ${err.description}';
                  });
                }
              },
            ),
          )
          ..loadRequest(Uri.parse(url));
        _webController = ctrl;
        if (mounted) setState(() {});
      } catch (e) {
        setState(() {
          _isLoading = false;
          _errorMsg = 'Could not load secondary player: $e';
        });
      }
      return;
    }

    // Native ExoPlayer (MP4 / HLS)
    try {
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
      _videoController = ctrl;
      await ctrl.initialize();

      // Resume saved progress if same anime/episode
      if (mounted) {
        final saved = context.read<AppState>().progressFor(widget.anime.id);
        if (saved != null &&
            saved.episodeId == (_currentEpisode?.id ?? 'movie') &&
            saved.positionSeconds > 5 &&
            saved.positionSeconds < ctrl.value.duration.inSeconds - 10) {
          await ctrl.seekTo(Duration(seconds: saved.positionSeconds));
        }
      }

      await ctrl.setPlaybackSpeed(_playbackSpeed);
      await ctrl.play();
      ctrl.addListener(_onVideoTick);

      _progressTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        _saveCurrentProgress();
      });

      if (mounted) {
        setState(() => _isLoading = false);
        _scheduleHideControls();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMsg =
              'Failed to stream video.\nCheck your internet or try switching to Server 2.';
        });
      }
    }
  }

  void _onVideoTick() {
    if (!mounted) return;
    setState(() {});
  }

  void _saveCurrentProgress() {
    final c = _videoController;
    if (c == null || !c.value.isInitialized || !mounted) return;
    final pos = c.value.position.inSeconds;
    final dur = c.value.duration.inSeconds;
    if (dur <= 0) return;
    context.read<AppState>().saveProgress(
      animeId: widget.anime.id,
      episodeId: _currentEpisode?.id ?? 'movie',
      positionSeconds: pos,
      durationSeconds: dur,
    );
  }

  void _disposePlayers() {
    _hideTimer?.cancel();
    _progressTimer?.cancel();
    _videoController?.removeListener(_onVideoTick);
    _videoController?.dispose();
    _videoController = null;
    _webController = null;
  }

  void _scheduleHideControls() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted &&
          (_videoController?.value.isPlaying ?? false) &&
          !_useWebView) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHideControls();
  }

  void _applyOrientation({required bool fullscreen}) {
    _isFullscreen = fullscreen;
    if (fullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  void _switchServer(int slot) {
    if (_activeServer == slot) return;
    _saveCurrentProgress();
    setState(() => _activeServer = slot);
    _initCurrentSource();
  }

  void _playEpisode(Episode ep) {
    _saveCurrentProgress();
    setState(() => _currentEpisode = ep);
    _recordView();
    _initCurrentSource();
  }

  void _showSpeedSheet() {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: AniColors.surface,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: speeds.map((s) {
            final selected = s == _playbackSpeed;
            return ListTile(
              leading: Icon(
                selected ? Icons.check_rounded : Icons.speed_rounded,
                color: selected ? AniColors.red : Colors.white54,
              ),
              title: Text(
                '${s}x',
                style: TextStyle(
                  color: selected ? AniColors.red : Colors.white,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              onTap: () {
                setState(() => _playbackSpeed = s);
                _videoController?.setPlaybackSpeed(s);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showEpisodesDrawer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AniColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const Text(
              'Episodes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...widget.anime.episodes.map((ep) {
              final active = _currentEpisode?.id == ep.id;
              return ListTile(
                tileColor: active
                    ? AniColors.red.withValues(alpha: 0.16)
                    : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                leading: CircleAvatar(
                  backgroundColor: active ? AniColors.red : AniColors.card,
                  child: Text(
                    '${ep.episodeNumber}',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                title: Text(
                  ep.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('S${ep.seasonNumber} • ${ep.durationMinutes}m'),
                onTap: () {
                  Navigator.pop(ctx);
                  _playEpisode(ep);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  String _fmt(Duration d) {
    final total = d.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _saveCurrentProgress();
    _disposePlayers();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppState>().settings;
    final c = _videoController;
    final isInit = c != null && c.value.isInitialized;
    final pos = isInit ? c.value.position : Duration.zero;
    final dur = isInit ? c.value.duration : const Duration(seconds: 1);

    final titleText = widget.anime.type == AnimeType.movie
        ? widget.anime.title
        : '${widget.anime.title} • S${_currentEpisode?.seasonNumber ?? 1}:E${_currentEpisode?.episodeNumber ?? 1}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _useWebView ? null : _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video / WebView Surface
            if (_useWebView && _webController != null)
              Padding(
                padding: const EdgeInsets.only(top: 54),
                child: WebViewWidget(controller: _webController!),
              )
            else if (isInit)
              Center(
                child: AspectRatio(
                  aspectRatio: c.value.aspectRatio > 0
                      ? c.value.aspectRatio
                      : 16 / 9,
                  child: VideoPlayer(c),
                ),
              ),

            // Loading Spinner
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: AniColors.red),
              ),

            // Error State
            if (_errorMsg != null)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AniColors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AniColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AniColors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _errorMsg!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                            onPressed: _initCurrentSource,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AniColors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Retry'),
                          ),
                          if (_activeServer == 1 && _secondaryUrl.isNotEmpty)
                            OutlinedButton(
                              onPressed: () => _switchServer(2),
                              child: Text('Try $_secondaryLabel'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            // Top Overlay Bar (always visible on WebView or when controls shown)
            if (_showControls || _useWebView || _errorMsg != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    MediaQuery.of(context).padding.top + 6,
                    12,
                    12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.85),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          titleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      // Server Switcher Pills
                      _serverChip(1, 'MP4'),
                      if (settings.secondaryServerEnabled &&
                          _secondaryUrl.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        _serverChip(2, _secondaryLabel),
                      ],
                      if (_activeUrl.isNotEmpty)
                        IconButton(
                          tooltip: 'Open externally',
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            color: Colors.white70,
                            size: 20,
                          ),
                          onPressed: () async {
                            final uri = Uri.tryParse(_activeUrl);
                            if (uri != null) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),

            // Center Play/Pause + Skip Controls (Native player)
            if (!_useWebView && _showControls && isInit)
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      iconSize: 40,
                      color: Colors.white,
                      icon: const Icon(Icons.replay_10_rounded),
                      onPressed: () {
                        c.seekTo(pos - const Duration(seconds: 10));
                        _scheduleHideControls();
                      },
                    ),
                    const SizedBox(width: 34),
                    GestureDetector(
                      onTap: () {
                        if (c.value.isPlaying) {
                          c.pause();
                        } else {
                          c.play();
                          _scheduleHideControls();
                        }
                      },
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          c.value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                    const SizedBox(width: 34),
                    IconButton(
                      iconSize: 40,
                      color: Colors.white,
                      icon: const Icon(Icons.forward_10_rounded),
                      onPressed: () {
                        c.seekTo(pos + const Duration(seconds: 10));
                        _scheduleHideControls();
                      },
                    ),
                  ],
                ),
              ),

            // Bottom Scrub Bar & Actions
            if (!_useWebView && _showControls && isInit)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.88),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            _fmt(pos),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: pos.inMilliseconds
                                  .clamp(0, dur.inMilliseconds)
                                  .toDouble(),
                              min: 0,
                              max: dur.inMilliseconds > 0
                                  ? dur.inMilliseconds.toDouble()
                                  : 1,
                              activeColor: AniColors.red,
                              inactiveColor: Colors.white30,
                              onChanged: (val) => c.seekTo(
                                Duration(milliseconds: val.round()),
                              ),
                            ),
                          ),
                          Text(
                            _fmt(dur),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton.icon(
                            onPressed: _showSpeedSheet,
                            icon: const Icon(
                              Icons.speed_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: Text(
                              '${_playbackSpeed}x',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          if (widget.anime.type == AnimeType.series &&
                              widget.anime.episodes.isNotEmpty)
                            TextButton.icon(
                              onPressed: _showEpisodesDrawer,
                              icon: const Icon(
                                Icons.video_library_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: const Text(
                                'Episodes',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _applyOrientation(fullscreen: !_isFullscreen);
                              });
                            },
                            icon: Icon(
                              _isFullscreen
                                  ? Icons.screen_rotation_rounded
                                  : Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: Text(
                              _isFullscreen ? 'Portrait' : 'Landscape',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _serverChip(int slot, String label) {
    final active = _activeServer == slot;
    return GestureDetector(
      onTap: () => _switchServer(slot),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AniColors.red : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AniColors.red : Colors.white30,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
