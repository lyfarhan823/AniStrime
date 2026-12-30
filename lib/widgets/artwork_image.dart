import 'package:flutter/material.dart';
import '../theme/anistrime_theme.dart';

class ArtworkImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const ArtworkImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    Widget child;

    if (trimmed.isEmpty) {
      child = _fallback();
    } else if (trimmed.startsWith('assets/')) {
      child = Image.asset(
        trimmed,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else {
      child = Image.network(
        trimmed,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, img, progress) {
          if (progress == null) return img;
          return Container(
            width: width,
            height: height,
            color: AniColors.card,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AniColors.red,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1F1F28), Color(0xFF101016)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.movie_creation_outlined,
          color: AniColors.textMuted,
          size: 28,
        ),
      ),
    );
  }
}
