import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../models/challenges.dart';
import '../models/story.dart';
import '../models/story_data.dart';
import '../services/access_code_api.dart';
import '../services/premium_service.dart';
import '../services/storage_service.dart';
import '../services/theme_controller.dart';
import '../theme/app_theme.dart';
import '../theme/text_direction.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/access_code_dialog.dart';
import '../widgets/contact_card.dart';

/// The store's page for managing this app's subscription.
Uri get _manageSubscriptionUri => PremiumService.isApple
    ? Uri.parse('https://apps.apple.com/account/subscriptions')
    : Uri.parse(
        'https://play.google.com/store/account/subscriptions'
        '?package=com.imaanakhlaq.qissora',
      );

/// Simple parents dashboard shown after successful PIN entry:
/// change PIN, edit child's name, and see app info.
class ParentsDashboardScreen extends StatefulWidget {
  const ParentsDashboardScreen({super.key});

  @override
  State<ParentsDashboardScreen> createState() => _ParentsDashboardScreenState();
}

class _ParentsDashboardScreenState extends State<ParentsDashboardScreen> {
  void _showChangePinDialog() {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Set New PIN',
          style: AppTheme.headline(size: 18, color: c.headline),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: const InputDecoration(hintText: 'New 4-digit PIN'),
            ),
            // Asking twice: a typo here would lock the parent out of their
            // own dashboard with no way to recover it.
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: const InputDecoration(hintText: 'Repeat the PIN'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final pin = pinController.text.trim();
              final confirm = confirmController.text.trim();

              // Must be exactly 4 digits (maxLength alone doesn't stop
              // letters/spaces from being saved as the PIN).
              String? problem;
              if (!StorageService.isFourDigitPin(pin)) {
                problem = 'PIN must be exactly 4 digits';
              } else if (pin != confirm) {
                problem = 'The two PINs do not match';
              }
              if (problem != null) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(problem), backgroundColor: c.error),
                );
                return;
              }

              await StorageService.setParentPin(pin);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN updated successfully')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangeNameDialog() {
    final controller = TextEditingController(
      text: StorageService.getChildName(),
    );
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          "Child's Name",
          style: AppTheme.headline(size: 18, color: c.headline),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter child's name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await StorageService.setChildName(controller.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) setState(() {});
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showStoryListDialog({
    required String title,
    required List<String> ids,
    required Future<void> Function() onClear,
  }) {
    final stories = ids
        .map(StoryData.byId)
        .whereType<Story>()
        .toList(growable: false);
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: AppTheme.headline(size: 18, color: c.headline),
        ),
        content: stories.isEmpty
            ? Text(
                'Nothing here yet.',
                style: AppTheme.body(color: c.onSurfaceVariant),
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: stories
                      .map(
                        (s) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              s.coverAsset,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            s.title,
                            style: AppTheme.body(size: 14, color: c.onSurface),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
        actions: [
          if (stories.isNotEmpty)
            TextButton(
              onPressed: () async {
                await onClear();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text('Clear all', style: TextStyle(color: c.error)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: const Text('Parents Dashboard')),
      body: SafeArea(
        // Live-updates the counters/name whenever storage changes
        // (settings box for name/pin/favs, progress box for listen stats).
        child: ValueListenableBuilder(
          valueListenable: StorageService.settingsListenable(),
          builder: (context, _, _) => ValueListenableBuilder(
            valueListenable: StorageService.progressListenable(),
            builder: (context, _, _) => _buildBody(context, c),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppColors c) {
    final favs = StorageService.getFavorites();
    final saved = StorageService.getSavedStories();
    final plays = StorageService.totalPlays();
    final completed = StorageService.completedCount();
    final theme = context.watch<ThemeController>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _AccountCard(),
        const SizedBox(height: 14),
        // Not on iOS: Apple only lets approved nonprofits ask for donations,
        // and never through a payment arranged outside the App Store.
        if (!PremiumService.isApple) ...[
          const _DonateCard(),
          const SizedBox(height: 20),
        ] else
          const SizedBox(height: 6),

        // ---- What to try with your child today ----
        const _ChallengeCard(),

        // ---- Listening stats ----
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.headphones,
                value: '$plays',
                label: plays == 1 ? 'Listen' : 'Listens',
                tint: c.secondaryFixed,
                fg: c.secondaryDeep,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle_outline,
                value: '$completed / ${StoryData.allStories.length}',
                label: 'Completed',
                tint: c.tertiaryFixed,
                fg: c.tertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.child_care,
          title: "Child's Name",
          subtitle: StorageService.getChildName(),
          onTap: _showChangeNameDialog,
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.lock_reset,
          title: 'Change Parents PIN',
          subtitle: StorageService.isUsingDefaultPin()
              ? 'Still the default PIN - tap to change it'
              : 'Update the 4-digit access code',
          onTap: _showChangePinDialog,
          warn: StorageService.isUsingDefaultPin(),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.favorite_outline,
          title: 'Saved Favorites',
          subtitle:
              '${favs.length} ${favs.length == 1 ? 'story' : 'stories'} saved',
          onTap: () => _showStoryListDialog(
            title: 'Saved Favorites',
            ids: favs,
            onClear: StorageService.clearFavorites,
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.bookmark_border,
          title: 'Saved Stories',
          subtitle:
              '${saved.length} ${saved.length == 1 ? 'story' : 'stories'} in the library',
          onTap: () => _showStoryListDialog(
            title: 'Saved Stories',
            ids: saved,
            onClear: StorageService.clearSavedStories,
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: c.isDark ? Icons.dark_mode : Icons.light_mode,
          title: 'Night Mode',
          subtitle: switch (theme.mode) {
            ThemeMode.dark => 'Always on',
            ThemeMode.light => 'Always off',
            ThemeMode.system => 'Follows phone setting',
          },
          onTap: _showThemeDialog,
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.restart_alt,
          title: 'Reset Listening History',
          subtitle: 'Clear progress & play counts for all stories',
          onTap: _confirmResetProgress,
        ),
        const SizedBox(height: 28),
        Center(
          child: Text(
            '$appName v$appVersion',
            style: AppTheme.body(size: 12, color: c.outline),
          ),
        ),
      ],
    );
  }

  void _showThemeDialog() {
    final theme = context.read<ThemeController>();
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          'Night Mode',
          style: AppTheme.headline(size: 18, color: c.headline),
        ),
        children: [
          RadioGroup<ThemeMode>(
            groupValue: theme.mode,
            onChanged: (m) {
              if (m != null) theme.setMode(m);
              Navigator.pop(ctx);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in const [
                  (
                    ThemeMode.system,
                    'Follow phone setting',
                    Icons.phone_android,
                  ),
                  (ThemeMode.light, 'Always light', Icons.light_mode),
                  (ThemeMode.dark, 'Always dark', Icons.dark_mode),
                ])
                  RadioListTile<ThemeMode>(
                    value: entry.$1,
                    activeColor: c.primaryDeep,
                    secondary: Icon(entry.$3, color: c.onSurfaceVariant),
                    title: Text(
                      entry.$2,
                      style: AppTheme.body(size: 14, color: c.onSurface),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmResetProgress() {
    final c = context.colors;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Reset Listening History?',
          style: AppTheme.headline(size: 18, color: c.headline),
        ),
        content: Text(
          'This clears "continue listening" positions and play counts for '
          'every story. Favorites and saved stories are kept.',
          style: AppTheme.body(size: 14, color: c.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await StorageService.clearAllProgress();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Listening history cleared')),
                );
              }
            },
            child: Text('Reset', style: TextStyle(color: c.error)),
          ),
        ],
      ),
    );
  }
}

/// The family's plan and Google account: upgrade, restore a subscription
/// bought before, or manage it in Google Play.
class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();
    final isPremium = premium.isPremium;
    final code = premium.isSubscribed ? null : premium.codeKind;
    final codeUntil = code == null ? null : premium.codeUntil;
    final codeDaysLeft = code == null ? null : premium.codeDaysLeft;
    // A school trial is a taste, so the way to keep listening stays in view.
    final canBuy = !isPremium || code == CodeKind.school;
    // A code can be entered by a family without one, by one on a school
    // trial, or by a VIP one whose year is nearly up.
    // Not on iOS: codes need a Google account, and Apple wants ad-free
    // access bought through the App Store.
    final offerCode =
        !PremiumService.isApple &&
        !premium.isSubscribed &&
        (code != CodeKind.vip || (codeDaysLeft ?? 0) < 30);
    // On iOS the App Store account carries the purchase, so there is no
    // Google sign-in to offer.
    final googleAccount = !PremiumService.isApple;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPremium
              ? [AppColors.light.secondary, AppColors.light.secondaryDeep]
              : [AppColors.light.headline, AppColors.light.tertiary],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isPremium ? Icons.workspace_premium : Icons.person_outline,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPremium ? 'Ad-free' : 'Free, with ads',
                      style: AppTheme.headline(size: 18, color: Colors.white),
                    ),
                    Text(
                      _planLine(isPremium, code, codeUntil, codeDaysLeft),
                      style: AppTheme.body(
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (canBuy)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => showPaywall(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.light.secondary,
                ),
                icon: const Icon(Icons.block, size: 20),
                label: const Text('Remove ads'),
              ),
            ),
          Wrap(
            spacing: 4,
            children: [
              if (canBuy)
                _AccountAction(
                  label: 'Restore purchase',
                  onTap: () =>
                      runPremiumAction(context, premium.restore, gate: false),
                ),
              if (offerCode)
                _AccountAction(
                  label: 'Have a code?',
                  onTap: () => showAccessCodeDialog(context),
                ),
              _AccountAction(
                label: 'Manage subscription',
                onTap: () => launchUrl(
                  _manageSubscriptionUri,
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
          if (!googleAccount)
            const SizedBox.shrink()
          else if (premium.accountEmail case final email?) ...[
            const Divider(color: Colors.white24, height: 20),
            Row(
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white70,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    email,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(
                      size: 13,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 4,
              children: [
                _AccountAction(label: 'Sign out', onTap: premium.signOut),
                _AccountAction(
                  label: 'Delete account',
                  onTap: () => _confirmDeleteAccount(context, premium),
                ),
              ],
            ),
          ] else ...[
            const Divider(color: Colors.white24, height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                // The Parents area is already behind the PIN, so no
                // grown-up question here.
                onPressed: () =>
                    runPremiumAction(context, premium.signIn, gate: false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                icon: const Icon(Icons.login_rounded, size: 20),
                label: const Text('Sign in with Google'),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'New phone? Sign in to keep it ad-free.',
              style: AppTheme.body(
                size: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Donations are arranged by hand: the button opens a WhatsApp chat with the
/// team, who send the payment details there. No money moves in the app.
class _DonateCard extends StatelessWidget {
  const _DonateCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surfaceLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: c.primaryFixed,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.volunteer_activism, color: c.primaryDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Donate to Qissora',
                      style: AppTheme.headline(size: 18, color: c.headline),
                    ),
                    Text(
                      'Help us keep every story free and record new ones.',
                      style: AppTheme.body(size: 13, color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => openWhatsApp(
                context,
                message:
                    'Assalam o Alaikum! I would like to donate to Qissora. '
                    'Please share the payment details.',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1FA855),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.chat_rounded, size: 20),
              label: const Text('Donate via WhatsApp'),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Opens WhatsApp ($contactWhatsAppDisplay). We will send the '
            'payment details there.',
            style: AppTheme.body(size: 12, color: c.outline),
          ),
        ],
      ),
    );
  }
}

/// What the family's plan gives them, under its name on the account card.
String _planLine(
  bool isPremium,
  CodeKind? code,
  DateTime? until,
  int? daysLeft,
) {
  if (code != null && until != null && daysLeft != null) {
    final date = DateFormat.yMMMd().format(until);
    final left = switch (daysLeft) {
      < 1 => 'in less than a day',
      1 => 'in 1 day',
      _ => 'in $daysLeft days',
    };
    return switch (code) {
      CodeKind.vip when daysLeft >= 30 => 'VIP: no ads until $date',
      CodeKind.vip => 'VIP ends $left, on $date. Ask us for a new code.',
      CodeKind.school when daysLeft >= 7 => 'School: no ads until $date',
      CodeKind.school =>
        'School code ends $left, on $date. Ads come back after that.',
    };
  }
  return isPremium
      ? 'Every story, no ads. Thank you!'
      : 'Every story is free. Remove ads anytime.';
}

/// Removes the Google account from Qissora, after saying plainly that the
/// subscription itself is cancelled in Google Play.
Future<void> _confirmDeleteAccount(
  BuildContext context,
  PremiumService premium,
) async {
  final c = context.colors;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text(
        'This signs your Google account out of Qissora, removes its access, '
        'and deletes any VIP or school code record we hold for it. Google '
        'will ask you to confirm the account first. It does not cancel a '
        'subscription: to stop paying, use "Manage subscription" in Google '
        'Play.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text('Delete', style: TextStyle(color: c.error)),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final forgotten = await premium.deleteAccount();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          forgotten
              ? 'Account removed'
              : 'Account removed from this phone, but your code record '
                    "couldn't be deleted. Sign in again and retry when "
                    "you're online, or write to us.",
        ),
      ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AccountAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
          decorationColor: Colors.white,
        ),
      ),
    );
  }
}

/// Today's challenge: the small thing the last episode asked the child to
/// go and do.
///
/// It follows what the child actually listened to rather than the calendar,
/// because the challenge only makes sense next to its story. Nothing here
/// is tracked — a parent reads it and decides for themselves.
class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final storyId = StorageService.getLastStoryId();
    final story = storyId == null ? null : StoryData.byId(storyId);
    final challenge = storyId == null ? null : challengesByStoryId[storyId];

    if (story == null || challenge == null) return const _NoChallengeYet();

    final dir = textDirectionOf(challenge.mission);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: c.secondaryFixed,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 18, color: c.secondaryDeep),
              const SizedBox(width: 8),
              Text(
                'TODAY\'S CHALLENGE',
                style: AppTheme.body(
                  size: 11,
                  weight: FontWeight.w700,
                  color: c.secondaryDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            challenge.title,
            textDirection: textDirectionOf(challenge.title),
            style: AppTheme.headline(size: 18, color: c.headline),
          ),
          const SizedBox(height: 8),
          Text(
            challenge.mission,
            textDirection: dir,
            style: AppTheme.body(
              size: 14,
              color: c.onSurface,
            ).copyWith(height: 1.5),
          ),
          if (challenge.hasReflection) ...[
            const SizedBox(height: 12),
            _ChallengeAside(
              label: 'Ask afterwards',
              text: challenge.reflection,
            ),
          ],
          if (challenge.hasLevelUp) ...[
            const SizedBox(height: 12),
            _ChallengeAside(label: 'Level up', text: challenge.levelUp),
          ],
          const SizedBox(height: 14),
          Text(
            'From ${story.title}',
            textDirection: textDirectionOf(story.title),
            style: AppTheme.body(size: 12, color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// The "ask afterwards" and "level up" notes under a challenge.
class _ChallengeAside extends StatelessWidget {
  final String label;
  final String text;

  const _ChallengeAside({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceLowest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTheme.body(
              size: 10,
              weight: FontWeight.w700,
              color: c.secondaryDeep,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            textDirection: textDirectionOf(text),
            style: AppTheme.body(
              size: 13,
              color: c.onSurfaceVariant,
            ).copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

/// Shown until the child has listened to something.
class _NoChallengeYet extends StatelessWidget {
  const _NoChallengeYet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s challenge',
            style: AppTheme.headline(size: 17, color: c.headline),
          ),
          const SizedBox(height: 6),
          Text(
            'Every story closes with something small to go and try. Play an '
            'episode together, and it will appear here.',
            style: AppTheme.body(
              size: 13,
              color: c.onSurfaceVariant,
            ).copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color tint;
  final Color fg;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(height: 10),
          Text(value, style: AppTheme.headline(size: 22, color: c.headline)),
          Text(
            label,
            style: AppTheme.body(size: 12, color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Draws the card in the warning colour - used for the "you are still on
  /// the default PIN" nudge.
  final bool warn;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surfaceLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: warn
                ? c.error.withValues(alpha: 0.55)
                : c.outlineVariant.withValues(alpha: c.isDark ? 0.5 : 0.15),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: warn ? c.error.withValues(alpha: 0.12) : c.primaryFixed,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: warn ? c.error : c.primaryDeep),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: c.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      size: 13,
                      color: warn ? c.error : c.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: c.outline),
          ],
        ),
      ),
    );
  }
}
