
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ani_dash/core/services/auth_provider_enum.dart';
import 'package:ani_dash/core/models/auth/user.dart';
import 'package:ani_dash/shared/auth/providers/auth_notifier.dart';
import 'package:ani_dash/features/home/view/widget/search_model.dart';
import 'package:ani_dash/shared/providers/settings/experimental_notifier.dart';
import 'package:ani_dash/core/utils/greeting_methods.dart';
import 'package:ani_dash/core/services/notification_inbox_service.dart';
import 'package:ani_dash/features/ai/view/widgets/ask_nia_button.dart';
import 'package:ani_dash/shared/localization/localized_text.dart';

// Nostalgic shoujo-inspired palette.
class _RomcomColors {
  static const cream = Color(0xFFFFF8F1);
  static const softCream = Color(0xFFFFF0E9);
  static const dustyRose = Color(0xFFD99AA5);
  static const roseLight = Color(0xFFF3D8D9);
  static const burgundy = Color(0xFF713E50);
  static const mutedText = Color(0xFF96747B);
  static const border = Color(0xFFEBD5D1);

  static const darkBackground = Color(0xFF211820);
  static const darkSurface = Color(0xFF33232F);
  static const darkRose = Color(0xFFD9A0AE);
  static const darkText = Color(0xFFFFE9E5);
}

class HeaderSection extends ConsumerWidget {
  final bool isDesktop;

  const HeaderSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePlatform = ref.watch(
      authProvider.select((s) => s.activePlatform),
    );

    final user = ref.watch(
      authProvider.select(
        (s) =>
            activePlatform == AuthPlatform.anilist
                ? s.anilistUser
                : s.malUser,
      ),
    );

    final useNewUI = ref.watch(
      experimentalProvider.select((s) => s.newUI),
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark
        ? _RomcomColors.darkRose
        : _RomcomColors.burgundy;

    return Column(
      children: [
        SizedBox(height: MediaQuery.viewPaddingOf(context).top),

        if (!useNewUI) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: UserProfileCard(user: user)),
              const SizedBox(width: 10),
              ActionPanel(isDesktop: isDesktop),
            ],
          ),
          const SizedBox(height: 12),
          const _DiscoverCard(),
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 10,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.push(
                    user != null
                        ? '/settings/account/profile'
                        : '/settings/account',
                  ),
                  child: _UserAvatar(user: user, size: 48),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LocalizedText(
                        getGreeting(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: LocalizedText(
                          user?.name ?? 'Guest',
                          maxLines: 1,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: isDark
                                ? _RomcomColors.darkText
                                : _RomcomColors.burgundy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                const AskNiaButton(compact: true),
                const SizedBox(width: 6),
                const _NewsActionBadge(),
                const SizedBox(width: 6),
                const _NotificationInboxButton(),
                const SizedBox(width: 6),
                _ActionButton(
                  icon: Icons.settings_outlined,
                  onTap: () {
                    if (isDesktop) {
                      context.go('/settings/ui');
                    } else {
                      context.push('/settings');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
      ],
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  const _DiscoverCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _HeaderBaseCard(
      onTap: () => context.go('/browse'),
      gradient: LinearGradient(
        colors: isDark
            ? [
                _RomcomColors.darkSurface,
                _RomcomColors.darkBackground,
              ]
            : [
                _RomcomColors.softCream,
                _RomcomColors.cream,
                const Color(0xFFF8E5E5),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: isDark
                  ? _RomcomColors.darkRose.withValues(alpha: 0.18)
                  : _RomcomColors.roseLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Iconsax.discover_1,
              color: isDark
                  ? _RomcomColors.darkRose
                  : _RomcomColors.burgundy,
              size: 23,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(child: _DiscoverTextContent()),
          Icon(
            Iconsax.arrow_right_3,
            color: isDark
                ? _RomcomColors.darkRose
                : _RomcomColors.burgundy,
            size: 19,
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }
}

class _DiscoverTextContent extends StatelessWidget {
  const _DiscoverTextContent();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalizedText(
          'Discover Anime',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: isDark
                ? _RomcomColors.darkText
                : _RomcomColors.burgundy,
          ),
        ),
        LocalizedText(
          'Find your next favorite series',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isDark
                ? _RomcomColors.darkRose
                : _RomcomColors.mutedText,
          ),
        ),
      ],
    );
  }
}

class _NewsActionBadge extends ConsumerWidget {
  const _NewsActionBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ActionButton(
      icon: Iconsax.document_text,
      onTap: () => context.push('/news'),
    );
  }
}

class UserProfileCard extends StatelessWidget {
  final AuthUser? user;

  const UserProfileCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _HeaderBaseCard(
      onTap: () => context.push(
        user != null
            ? '/settings/account/profile'
            : '/settings/account',
      ),
      child: Row(
        children: [
          _UserAvatar(user: user),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  user != null ? getGreeting() : 'Welcome!',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? _RomcomColors.darkRose
                        : _RomcomColors.mutedText,
                  ),
                ),
                LocalizedText(
                  user?.name ?? 'Guest',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? _RomcomColors.darkText
                        : _RomcomColors.burgundy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final AuthUser? user;
  final double size;

  const _UserAvatar({this.user, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final decoration = BoxDecoration(
      color: isDark
          ? _RomcomColors.darkSurface
          : _RomcomColors.roseLight,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark
            ? _RomcomColors.darkRose.withValues(alpha: 0.5)
            : _RomcomColors.dustyRose.withValues(alpha: 0.6),
        width: 1.2,
      ),
    );

    if (user == null) {
      return Container(
        width: size,
        height: size,
        decoration: decoration,
        child: Icon(
          Iconsax.user,
          color: isDark
              ? _RomcomColors.darkRose
              : _RomcomColors.burgundy,
        ),
      );
    }

    return Hero(
      tag: 'user-avatar',
      child: Container(
        width: size,
        height: size,
        decoration: decoration,
        padding: const EdgeInsets.all(2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: CachedNetworkImage(
            imageUrl: user!.avatarUrl ?? '',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => Container(
              color: decoration.color,
              child: const Icon(Icons.person),
            ),
            placeholder: (_, _) => Container(
              color: decoration.color,
            ),
          ),
        ),
      ),
    );
  }
}

class ActionPanel extends StatelessWidget {
  final bool isDesktop;

  const ActionPanel({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final shortcuts = <ShortcutActivator, Intent>{
      for (var key in LogicalKeyboardKey.knownLogicalKeys)
        if (key.keyLabel.length == 1 &&
            RegExp(r'[a-zA-Z0-9]').hasMatch(key.keyLabel))
          SingleActivator(key): const OpenSearchIntent(),
    };

    return FocusableActionDetector(
      autofocus: true,
      shortcuts: shortcuts,
      actions: {
        OpenSearchIntent: CallbackAction<OpenSearchIntent>(
          onInvoke: (_) => showSearchModal(context, 'search_fab'),
        ),
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDesktop) ...[
            const _NewsActionBadge(),
            const SizedBox(width: 7),
            const _NotificationInboxButton(),
            const SizedBox(width: 7),
          ],
          const _ActionButton(
            icon: Iconsax.setting_2,
            route: '/settings',
          ),
        ],
      ),
    );
  }
}

class _NotificationInboxButton extends ConsumerWidget {
  const _NotificationInboxButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationCountProvider);

    return Badge(
      isLabelVisible: count > 0,
      label: LocalizedText(count > 99 ? '99+' : '$count'),
      child: _ActionButton(
        icon: Icons.notifications_none_rounded,
        onTap: () async {
          await context.push('/notifications');
          ref.read(unreadNotificationCountProvider.notifier).refresh();
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String? route;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    this.route,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark
          ? _RomcomColors.darkSurface
          : _RomcomColors.roseLight.withValues(alpha: 0.75),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark
              ? _RomcomColors.darkRose.withValues(alpha: 0.25)
              : _RomcomColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap ?? (route != null ? () => context.push(route!) : null),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            color: isDark
                ? _RomcomColors.darkRose
                : _RomcomColors.burgundy,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _HeaderBaseCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;

  const _HeaderBaseCard({
    required this.child,
    this.onTap,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(21);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isDark
              ? _RomcomColors.darkRose.withValues(alpha: 0.2)
              : _RomcomColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.12)
                : _RomcomColors.burgundy.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: color ??
              (isDark
                  ? _RomcomColors.darkSurface
                  : _RomcomColors.cream),
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(gradient: gradient),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OpenSearchIntent extends Intent {
  const OpenSearchIntent();
}
