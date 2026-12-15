
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ani_dash/features/news/view/news_screen.dart';
import 'package:ani_dash/features/news/view/widgets/news_card.dart';
import 'package:ani_dash/features/news/view_model/news_provider.dart';
import 'package:ani_dash/core/constants/anidash_social.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';

class _RomcomNewsColors {
  static const cream = Color(0xFFFFF8F1);
  static const roseLight = Color(0xFFF3D8D9);
  static const burgundy = Color(0xFF713E50);
  static const mutedText = Color(0xFF96747B);
  static const border = Color(0xFFEBD5D1);

  static const darkSurface = Color(0xFF33232F);
  static const darkRose = Color(0xFFD9A0AE);
  static const darkText = Color(0xFFFFE9E5);
}

class HomeNewsSection extends ConsumerWidget {
  const HomeNewsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final headingColor = isDark
        ? _RomcomNewsColors.darkText
        : _RomcomNewsColors.burgundy;

    final mutedColor = isDark
        ? _RomcomNewsColors.darkRose
        : _RomcomNewsColors.mutedText;

    return newsAsync.when(
      skipLoadingOnReload: true,
      data: (newsList) {
        if (newsList.isEmpty) return const SizedBox.shrink();

        final displayList = newsList.take(7).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LocalizedText(
                        'Latest News',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: headingColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 38,
                        height: 3,
                        decoration: BoxDecoration(
                          color: isDark
                              ? _RomcomNewsColors.darkRose
                              : _RomcomNewsColors.burgundy,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NewsActionButton(
                        icon: Icons.camera_alt_rounded,
                        tooltip: 'Instant news on Instagram',
                        isDark: isDark,
                        onPressed: () => launchUrl(
                          Uri.parse(AniDashSocial.instagramUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _NewsActionButton(
                        icon: Icons.arrow_forward_rounded,
                        tooltip: 'View All News',
                        isDark: isDark,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NewsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final news = displayList[index];

                  return Container(
                    width: 280,
                    margin: const EdgeInsets.only(right: 12),
                    child: NewsCard(news: news),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _NewsActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isDark;
  final VoidCallback onPressed;

  const _NewsActionButton({
    required this.icon,
    required this.tooltip,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark
          ? _RomcomNewsColors.darkSurface
          : _RomcomNewsColors.roseLight.withValues(alpha: 0.75),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? _RomcomNewsColors.darkRose.withValues(alpha: 0.25)
              : _RomcomNewsColors.border,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Icon(
            icon,
            size: 20,
            color: isDark
                ? _RomcomNewsColors.darkRose
                : _RomcomNewsColors.burgundy,
          ),
        ),
      ),
    );
  }
}
