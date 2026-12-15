
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/core/models/universal/universal_media.dart';
import 'package:ani_dash/shared/ui/cards/spotlight/anime_spotlight_card.dart';
import 'package:ani_dash/shared/providers/settings/ui_notifier.dart';
import 'package:ani_dash/helpers/navigation.dart';

class SpotlightSection extends ConsumerStatefulWidget {
  final List<UniversalMedia>? spotlightAnime;

  const SpotlightSection({super.key, required this.spotlightAnime});

  @override
  ConsumerState<SpotlightSection> createState() => _SpotlightSectionState();
}

class _SpotlightSectionState extends ConsumerState<SpotlightSection> {
  bool _isHovered = false;

  final CarouselSliderController _carouselController =
      CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final trendingAnimes =
        (widget.spotlightAnime != null && widget.spotlightAnime!.isNotEmpty)
            ? widget.spotlightAnime!
            : List<UniversalMedia?>.filled(25, null);

    final cardMode = ref.watch(
      uiSettingsProvider.select((ui) => ui.spotlightCardStyle),
    );

    final carouselHeight = cardMode.getDimensions(context).height;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width > 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final arrowBackground = isDark
        ? const Color(0xFF33232F).withValues(alpha: 0.92)
        : const Color(0xFFFFF0E9).withValues(alpha: 0.96);

    final arrowForeground = isDark
        ? const Color(0xFFD9A0AE)
        : const Color(0xFF713E50);

    final arrowBorder = isDark
        ? const Color(0xFFD9A0AE).withValues(alpha: 0.35)
        : const Color(0xFFEBD5D1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(isDesktop ? 18 : 0),
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                      PointerDeviceKind.stylus,
                    },
                  ),
                  child: CarouselSlider.builder(
                    carouselController: _carouselController,
                    options: CarouselOptions(
                      height: carouselHeight,
                      autoPlay: !_isHovered,
                      autoPlayInterval: const Duration(seconds: 2),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 600,
                      ),
                      autoPlayCurve: Curves.easeInOutCubic,
                      pauseAutoPlayOnTouch: true,
                      pauseAutoPlayOnManualNavigate: true,
                      enableInfiniteScroll: true,
                      enlargeCenterPage: true,
                      enlargeStrategy: CenterPageEnlargeStrategy.height,
                      viewportFraction: isDesktop ? 1.0 : 0.9,
                      pageSnapping: true,
                    ),
                    itemCount: trendingAnimes.length,
                    itemBuilder: (context, index, realIndex) {
                      final anime = trendingAnimes[index];

                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                          isDesktop ? 4 : 0,
                          5,
                          isDesktop ? 4 : 0,
                          5,
                        ),
                        child: AnimeSpotlightCard(
                          onTap: (media) => anime?.id != null
                              ? navigateToDetail(
                                  context,
                                  media,
                                  anime?.id.toString() ?? '',
                                  forceFetch: true,
                                )
                              : null,
                          anime: anime,
                          mode: cardMode,
                          heroTag:
                              'spotlight_${anime?.id ?? 'loading_$index'}',
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Nostalgic shoujo-inspired desktop navigation arrows.
              if (isDesktop && _isHovered) ...[
                Positioned(
                  left: 12,
                  child: _SpotlightArrowButton(
                    icon: Iconsax.arrow_left_2,
                    tooltip: 'Previous Anime',
                    background: arrowBackground,
                    foreground: arrowForeground,
                    border: arrowBorder,
                    onPressed: () {
                      _carouselController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 12,
                  child: _SpotlightArrowButton(
                    icon: Iconsax.arrow_right_3,
                    tooltip: 'Next Anime',
                    background: arrowBackground,
                    foreground: arrowForeground,
                    border: arrowBorder,
                    onPressed: () {
                      _carouselController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _SpotlightArrowButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color background;
  final Color foreground;
  final Color border;
  final VoidCallback onPressed;

  const _SpotlightArrowButton({
    required this.icon,
    required this.tooltip,
    required this.background,
    required this.foreground,
    required this.border,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(13),
        elevation: 3,
        shadowColor: foreground.withValues(alpha: 0.15),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}
