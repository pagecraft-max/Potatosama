
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/shared/localization/app_localization_controller.dart';

void showSearchModal(BuildContext context, String heroTag) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, animation, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        final primary = isDark
            ? const Color(0xFFE5A6B9)
            : const Color(0xFF9D526D);

        final background = isDark
            ? const Color(0xFF281D25)
            : const Color(0xFFFFF8F3);

        final textColor = isDark
            ? const Color(0xFFF8EAF0)
            : const Color(0xFF49323D);

        final mutedColor = isDark
            ? const Color(0xFFC7AEB9)
            : const Color(0xFF8B737D);

        return FadeTransition(
          opacity: animation,
          child: Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
              Center(
                child: Hero(
                  tag: heroTag,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: SearchBar(
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 5,
                          ),
                        ),
                        leading: Icon(
                          Iconsax.search_normal,
                          color: primary,
                        ),
                        trailing: [
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: mutedColor,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(
                              color: primary.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                        ),
                        hintText: AppLocalizationController.instance.translate(
                          'Search anime...',
                        ),
                        hintStyle: WidgetStatePropertyAll(
                          TextStyle(
                            color: mutedColor,
                          ),
                        ),
                        textStyle: WidgetStatePropertyAll(
                          TextStyle(
                            color: textColor,
                          ),
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          background,
                        ),
                        elevation: const WidgetStatePropertyAll(0),
                        autoFocus: true,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) {
                          Navigator.of(context).pop();
                          context.go('/browse?keyword=$value');
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
