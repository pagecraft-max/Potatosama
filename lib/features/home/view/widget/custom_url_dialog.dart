
import 'package:flutter/material.dart';
import 'package:ani_dash/core/services/sniffer_service.dart';
import 'package:ani_dash/features/watch/view/custom_video_player_screen.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';
import 'package:ani_dash/shared/localization/app_localization_controller.dart';

void showCustomUrlDialog(BuildContext context) {
  showDialog(context: context, builder: (context) => const CustomUrlDialog());
}

class CustomUrlDialog extends StatefulWidget {
  const CustomUrlDialog({super.key});

  @override
  State<CustomUrlDialog> createState() => _CustomUrlDialogState();
}

class _CustomUrlDialogState extends State<CustomUrlDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _extractAndPlay() async {
    final url = _controller.text.trim();
    if (url.isEmpty || !url.startsWith('http')) {
      setState(() {
        _error = 'Please enter a valid website URL.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final streamUrl = await VideoSnifferService.extractVideoUrl(url);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (streamUrl != null) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CustomVideoPlayerScreen(url: streamUrl),
        ),
      );
    } else {
      setState(() {
        _error = 'Could not find any video stream on this page.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF281D25)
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

    final fieldBackground = isDark
        ? const Color(0xFF352630)
        : const Color(0xFFFFFDFB);

    final borderColor = primary.withValues(alpha: 0.3);

    return AlertDialog(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(
          color: borderColor,
          width: 1,
        ),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      title: LocalizedText(
        'Play Custom Video URL',
        style: theme.textTheme.titleLarge?.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.4,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocalizedText(
            'Paste a link to any anime episode page. The app will extract the video stream automatically.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: mutedColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
            ),
            cursorColor: primary,
            decoration: InputDecoration(
              hintText: AppLocalizationController.instance.translate(
                'https://...',
              ),
              hintStyle: TextStyle(
                color: mutedColor.withValues(alpha: 0.7),
              ),
              filled: true,
              fillColor: fieldBackground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: primary,
                  width: 1.6,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFD66B78)),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFD66B78),
                  width: 1.6,
                ),
              ),
              errorText: _error,
            ),
          ),
          if (_isLoading) ...[
            const SizedBox(height: 20),
            CircularProgressIndicator(
              color: primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 12),
            LocalizedText(
              'Sniffing video stream... Please wait.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: mutedColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: mutedColor,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
          ),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const LocalizedText('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: isDark
                ? const Color(0xFF291923)
                : Colors.white,
            disabledBackgroundColor: primary.withValues(alpha: 0.4),
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _isLoading ? null : _extractAndPlay,
          child: const LocalizedText(
            'Play',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
