
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/core/models/universal/universal_media.dart';
import 'package:ani_dash/core/utils/html_parser.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';

class DefaultSpotlight extends StatefulWidget {
  final UniversalMedia? anime;
  final String heroTag;
  final Function(UniversalMedia)? onTap;

  const DefaultSpotlight({
    super.key,
    required this.anime,
    required this.heroTag,
    this.onTap,
  });

  @override
  State<DefaultSpotlight> createState() => _DefaultSpotlightState();
}

class _DefaultSpotlightState extends State<DefaultSpotlight> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.anime == null) return const SizedBox.shrink();

    final size = MediaQuery.sizeOf(context);
    final isSmallScreen = size.width < 600;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final borderRadius = BorderRadius.circular(20.0);
    final shape = RoundedSuperellipseBorder(borderRadius: borderRadius);

    final imageUrl = widget.anime!.highResSpotlightImage;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => widget.onTap?.call(widget.anime!),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          transform:
              Matrix4.identity()..scaleByDouble(
                _isHovered ? 1.01 : 1.0,
                _isHovered ? 1.01 : 1.0,
                1,
                1,
              ),
          decoration: ShapeDecoration(
            shape: shape,
            shadows: [
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: _isHovered ? 0.25 : 0.15,
                ),
                blurRadius: _isHovered ? 30 : 20,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
            ],
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape),
            clipBehavior: Clip.antiAliasWithSaveLayer,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _isHovered ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  child: Hero(
                    tag: widget.heroTag,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.8),
                        Colors.black,
                        Colors.black,
                      ],
                      stops: const [0.0, 0.4, 0.75, 0.93, 1.0],
                    ),
                  ),
                ),
                const Positioned(
                  bottom: -1,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: ColoredBox(color: Colors.black),
                ),
                Positioned(
                  top: 24,
                  right: 24,
                  child: _buildScoreBadge(context, widget.anime?.averageScore),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSlide(
                          offset:
                              _isHovered
                                  ? const Offset(0, 0)
                                  : const Offset(0, 0.05),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutBack,
                          child: LocalizedText(
                            widget.anime!.title.english ??
                                widget.anime!.title.romaji ??
                                widget.anime!.title.native ??
                                'Unknown',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontSize: isSmallScreen ? 27 : 38,
                              height: 1.1,
                              letterSpacing: -0.5,
                              shadows: [
                                Shadow(
                                  color: const Color(0xFF8E465F)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!isSmallScreen &&
                            widget.anime!.description != null) ...[
                          const SizedBox(height: 12),
                          LocalizedText(
                            parseHtmlToString(widget.anime!.description!),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              height: 1.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _SpotlightChip(
                              icon: Iconsax.video_play,
                              label:
                                  widget.anime?.episodes != null
                                      ? '${widget.anime!.episodes} Episodes'
                                      : (widget.anime?.status == 'RELEASING'
                                          ? 'Ongoing'
                                          : 'Episodes TBA'),
                            ),
                            if (widget.anime?.duration != null)
                              _SpotlightChip(
                                icon: Iconsax.timer_1,
                                label: '${widget.anime!.duration} min',
                              ),
                            if (widget.anime?.format != null)
                              _SpotlightChip(
                                icon: Iconsax.monitor,
                                label: widget.anime!.format.toString(),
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
        ),
      ),
    );
  }

  Widget _buildScoreBadge(BuildContext context, dynamic score) {
    if (score == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF6D354B).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.star1, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          LocalizedText(
            ((score ?? 0) / 10).toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SpotlightChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF8E465F).withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          LocalizedText(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
