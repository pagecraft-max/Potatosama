
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';

void showTutorialSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const SafeArea(child: TutorialSheet()),
  );
}

class TutorialSheet extends StatefulWidget {
  const TutorialSheet({super.key});

  @override
  State<TutorialSheet> createState() => _TutorialSheetState();
}

class _TutorialSheetState extends State<TutorialSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Welcome to AniDash Extensions!',
      'description':
          'We have moved to a new Extension System for fetching videos. This means you can download your favorite Anime and Manga sources dynamically without app updates!',
      'icon': Iconsax.global_refresh,
    },
    {
      'title': 'Step 1: Go to Settings',
      'description':
          'First, open the Settings menu by tapping the gear icon on the top right of the Home screen.',
      'icon': Iconsax.setting_2,
    },
    {
      'title': 'Step 2: Open Extensions',
      'description':
          'In Settings, look for the "Extensions" tab. Tap on it to open the extension manager.',
      'icon': Icons.extension_outlined,
    },
    {
      'title': 'Step 3: Install Sources',
      'description':
          'You will see a list of available sources. Tap "Install" on the ones you want (like Gojo, Gogoanime, etc.).',
      'icon': Iconsax.document_download,
    },
    {
      'title': 'Step 4: Start Watching!',
      'description':
          'Once installed, the app will automatically use them to fetch episodes and streams when you tap on an Anime. Enjoy!',
      'icon': Iconsax.play_circle,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF211820)
        : const Color(0xFFFFF8F3);

    final primary = isDark
        ? const Color(0xFFE5A6B9)
        : const Color(0xFF9D526D);

    final textColor = isDark
        ? const Color(0xFFF8EAF0)
        : const Color(0xFF49323D);

    final mutedColor = isDark
        ? const Color(0xFFC7AEB9)
        : const Color(0xFF8B737D);

    final accentBackground = isDark
        ? const Color(0xFF382631)
        : const Color(0xFFF7E8EC);

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        border: Border.all(
          color: primary.withValues(alpha: 0.18),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LocalizedText(
                'How to Watch',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  letterSpacing: -0.4,
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: accentBackground,
                  foregroundColor: primary,
                ),
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => context.pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                final step = _steps[index];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: accentBackground,
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.08),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        step['icon'],
                        size: 52,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    LocalizedText(
                      step['title'],
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    LocalizedText(
                      step['description'],
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: mutedColor,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(
                  _steps.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.only(right: 8),
                    width: _currentPage == index ? 25 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? primary
                          : primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: isDark
                      ? const Color(0xFF291923)
                      : Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _nextPage,
                child: LocalizedText(
                  _currentPage == _steps.length - 1 ? 'Got it!' : 'Next',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
