
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/main.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';

class _TourColors {
  static const cream = Color(0xFFFFF8F1);
  static const softCream = Color(0xFFFFF0E9);
  static const rose = Color(0xFFD99AA5);
  static const roseLight = Color(0xFFF3D8D9);
  static const burgundy = Color(0xFF713E50);
  static const mutedText = Color(0xFF96747B);
  static const border = Color(0xFFEBD5D1);

  static const darkBackground = Color(0xFF211820);
  static const darkSurface = Color(0xFF33232F);
  static const darkRose = Color(0xFFD9A0AE);
  static const darkText = Color(0xFFFFE9E5);
}

class AppTourStep {
  final IconData icon;
  final String title;
  final String badge;
  final String description;
  final String tip;

  const AppTourStep({
    required this.icon,
    required this.title,
    required this.badge,
    required this.description,
    required this.tip,
  });
}

class AppTourDialog extends StatefulWidget {
  const AppTourDialog({super.key});

  static const String tourCompletedKey = 'has_completed_interactive_tour';

  static Future<void> showIfNeeded(BuildContext context) async {
    final hasCompleted = sharedPrefs.getBool(tourCompletedKey) ?? false;
    if (!hasCompleted && context.mounted) {
      await show(context);
    }
  }

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AppTourDialog(),
    );
  }

  @override
  State<AppTourDialog> createState() => _AppTourDialogState();
}

class _AppTourDialogState extends State<AppTourDialog> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  static const List<AppTourStep> _steps = [
    AppTourStep(
      icon: Iconsax.crown,
      badge: 'Welcome Guide',
      title: 'Welcome to AniDash!',
      description:
          'Your ultimate anime and manga streaming destination. Ultra-fast, clean, and completely customizable for anime fans.',
      tip: 'Everything you need to watch, read, and track in one place.',
    ),
    AppTourStep(
      icon: Iconsax.discover,
      badge: 'Home & Explore',
      title: 'Spotlight & Trending',
      description:
          'Discover featured spotlight anime, daily trending releases, seasonal shows, and top-rated classics right on your Home screen.',
      tip: 'Swipe across top spotlight banners for quick episode previews.',
    ),
    AppTourStep(
      icon: Iconsax.video_play,
      badge: 'Player Engine',
      title: 'Pro Video Playback',
      description:
          'Stream in crisp full HD with AniSkip auto intro/outro skipping, swipe gesture volume and brightness controls, and server selection.',
      tip: 'Tap the player gear icon to customize quality, speed, and audio.',
    ),
    AppTourStep(
      icon: Iconsax.subtitle,
      badge: 'Multi-Language',
      title: 'Subtitles & Audio in Your Language',
      description:
          'Enjoy full audio and subtitle support in Japanese, English, German, French, Hindi, and 14+ other languages. Auto-Enable Subtitles can be turned on or off anytime.',
      tip: 'Downloaded videos include full offline subtitle sidecars.',
    ),
    AppTourStep(
      icon: Iconsax.document_download,
      badge: 'Downloads & Sharing',
      title: 'Exact Quality Downloads',
      description:
          'Download episodes in exact chosen resolutions (360p to 1080p). Tap the Export / Share button on completed cards to open videos in VLC or send to external apps.',
      tip: 'Automatic cleanup keeps your storage free of temporary files.',
    ),
    AppTourStep(
      icon: Iconsax.magicpen,
      badge: 'AI Companion',
      title: 'Ask Nia AI Anytime',
      description:
          'Need what to watch next? Want to know which episode is filler or get watch orders for complex franchises? Tap Ask Nia anytime for instant answers.',
      tip: 'Find the Nia icon in the navigation bar to start chatting.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeTour() async {
    await sharedPrefs.setBool(AppTourDialog.tourCompletedKey, true);
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeTour();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totalSteps = _steps.length;
    final isLastStep = _currentStep == totalSteps - 1;

    final background = isDark
        ? _TourColors.darkBackground
        : _TourColors.cream;

    final surface = isDark
        ? _TourColors.darkSurface
        : _TourColors.softCream;

    final accent = isDark
        ? _TourColors.darkRose
        : _TourColors.burgundy;

    final textColor = isDark
        ? _TourColors.darkText
        : _TourColors.burgundy;

    final mutedColor = isDark
        ? _TourColors.darkRose
        : _TourColors.mutedText;

    final borderColor = isDark
        ? _TourColors.darkRose.withValues(alpha: 0.25)
        : _TourColors.border;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nostalgic progress header.
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
                    decoration: BoxDecoration(
                      color: surface,
                      border: Border(
                        bottom: BorderSide(color: borderColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.25),
                            ),
                          ),
                          child: LocalizedText(
                            'Step ${_currentStep + 1} of $totalSteps',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: accent,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: List.generate(totalSteps, (index) {
                            final isCurrent = index == _currentStep;
                            final isPassed = index < _currentStep;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              height: 6,
                              width: isCurrent ? 20 : 6,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? accent
                                    : isPassed
                                        ? accent.withValues(alpha: 0.5)
                                        : borderColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  // Tour content.
                  Flexible(
                    child: SizedBox(
                      height: 320,
                      child: PageView.builder(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: totalSteps,
                        onPageChanged: (index) {
                          setState(() => _currentStep = index);
                        },
                        itemBuilder: (context, index) {
                          final step = _steps[index];

                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                              24,
                              20,
                              24,
                              16,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.10),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.35),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.10),
                                        blurRadius: 16,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    step.icon,
                                    size: 32,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _TourColors.roseLight.withValues(
                                      alpha: isDark ? 0.12 : 0.8,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.18),
                                    ),
                                  ),
                                  child: LocalizedText(
                                    step.badge.toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1,
                                      fontSize: 10,
                                      color: mutedColor,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                LocalizedText(
                                  step.title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                    letterSpacing: -0.3,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                LocalizedText(
                                  step.description,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: mutedColor,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: borderColor,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Iconsax.lamp_on,
                                        size: 17,
                                        color: accent,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: LocalizedText(
                                          step.tip,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: textColor,
                                            fontWeight: FontWeight.w500,
                                            height: 1.35,
                                          ),
                                        ),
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
                  ),

                  // Bottom action bar.
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    decoration: BoxDecoration(
                      color: background,
                      border: Border(
                        top: BorderSide(color: borderColor),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _completeTour,
                          style: TextButton.styleFrom(
                            foregroundColor: mutedColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: const LocalizedText(
                            'Skip Tour',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        FilledButton.icon(
                          onPressed: _nextStep,
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: isDark
                                ? _TourColors.darkBackground
                                : Colors.white,
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: Icon(
                            isLastStep
                                ? Icons.check_circle_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: LocalizedText(
                            isLastStep ? 'Start Exploring' : 'Next',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
