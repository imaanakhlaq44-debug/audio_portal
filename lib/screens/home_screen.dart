import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/series.dart';
import '../models/story.dart';
import '../models/story_category.dart';
import '../models/story_data.dart';
import '../services/audio_player_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../theme/story_window.dart';
import '../theme/text_direction.dart';
import '../widgets/child_avatar.dart';
import '../widgets/mini_player.dart';
import 'bedtime_screen.dart';
import 'series_screen.dart';

/// Home: a story window, not a menu.
///
/// The screen opens inside tonight's story — its artwork fills the top, with
/// the title and one gold Play button set right on it. Everything else rides
/// up on a single sheet: where the child left off, values as round stickers,
/// and the Prophets. In Urdu the whole screen mirrors right to left.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: StorageService.languageListenable(),
    builder: (context, _, __) => _build(context, StorageService.getLanguage()),
  );

  Widget _build(BuildContext context, StoryLanguage language) {
    final c = context.colors;
    final featured = StoryData.featuredOn(DateTime.now(), language: language);
    final heroHeight = (MediaQuery.sizeOf(context).height * 0.56).clamp(
      400.0,
      540.0,
    );

    return Directionality(
      textDirection: language.direction,
      // The artwork runs under the status bar, which is dark at the top.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: ColoredBox(
          color: c.background,
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: heroHeight,
                  child: _StoryWindowHero(series: featured, language: language),
                ),
                Padding(
                  padding: EdgeInsets.only(top: heroHeight - 28),
                  child: _Sheet(language: language),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The story window
// ---------------------------------------------------------------------------

class _StoryWindowHero extends StatelessWidget {
  final Series series;
  final StoryLanguage language;
  const _StoryWindowHero({required this.series, required this.language});

  @override
  Widget build(BuildContext context) {
    final track = resumeTrackOf(series);
    final number = episodeNumber(track.title);
    final top = MediaQuery.paddingOf(context).top;

    return Semantics(
      container: true,
      label: language.pick('Tonight’s story', 'آج رات کی کہانی'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Never mirrored: the covers carry their title as lettering.
          Image.asset(
            series.coverAsset,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.3),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.2, 0.34, 0.56, 0.78, 1],
                colors: [
                  Color(0x800B1736),
                  Color(0x000B1736),
                  Color(0x000B1736),
                  Color(0xB80B1736),
                  Color(0xE00B1736),
                  Color(0xF00B1736),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: top + 8,
            start: 18,
            end: 18,
            child: _TopBar(language: language),
          ),
          PositionedDirectional(
            start: 22,
            end: 22,
            bottom: 28 + 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.nightlight_round,
                      size: 14,
                      color: StoryWindow.lanternSoft,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      language.pick('TONIGHT’S STORY', 'آج رات کی کہانی'),
                      style: StoryType.label(
                        language,
                        size: 11.5,
                        weight: FontWeight.w800,
                        color: StoryWindow.lanternSoft,
                      ).copyWith(letterSpacing: language.isUrdu ? 0 : 1.1),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  episodeName(track.title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: textDirectionOf(track.title),
                  style: StoryType.title(language, size: 36),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    series.title,
                    if (number != null)
                      language.pick('Episode $number', 'قسط $number'),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StoryType.label(
                    language,
                    size: 13.5,
                    weight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Flexible so a narrow phone or a long Urdu label
                    // shrinks the pill instead of overflowing the row.
                    Flexible(
                      child: _PlayPill(story: track, language: language),
                    ),
                    const SizedBox(width: 10),
                    _FavouriteButton(story: track, language: language),
                    const SizedBox(width: 10),
                    _GlassCircle(
                      icon: Icons.menu_book_rounded,
                      label: language.pick('Read along', 'ساتھ پڑھیں'),
                      onTap: () => openStory(context, track),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final StoryLanguage language;
  const _TopBar({required this.language});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ValueListenableBuilder(
          valueListenable: StorageService.childNameListenable(),
          builder: (context, _, __) => _Glass(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ChildAvatar(size: 32),
                const SizedBox(width: 9),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    StorageService.getChildName(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StoryType.label(
                      language,
                      size: 14,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        _LanguageSwitch(language: language),
        const SizedBox(width: 8),
        _GlassCircle(
          icon: Icons.bedtime_outlined,
          size: 40,
          label: language.pick('Bedtime mode', 'سونے کا وقت'),
          onTap: () => openBedtime(context),
        ),
      ],
    );
  }
}

/// EN / اردو on glass. Always laid out English-first so it doesn't jump
/// sides when the screen mirrors.
class _LanguageSwitch extends StatelessWidget {
  final StoryLanguage language;
  const _LanguageSwitch({required this.language});

  @override
  Widget build(BuildContext context) {
    Widget option(StoryLanguage value, String text) {
      final on = language == value;
      return Semantics(
        button: true,
        selected: on,
        label: value.label,
        child: GestureDetector(
          onTap: () => StorageService.setLanguage(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: on ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: value == StoryLanguage.urdu ? 14 : 12,
                fontWeight: FontWeight.w800,
                height: value == StoryLanguage.urdu ? 1.1 : 1.0,
                color: on
                    ? StoryWindow.night
                    : Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: _Glass(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(StoryLanguage.english, 'EN'),
            option(StoryLanguage.urdu, 'اردو'),
          ],
        ),
      ),
    );
  }
}

class _PlayPill extends StatelessWidget {
  final Story story;
  final StoryLanguage language;
  const _PlayPill({required this.story, required this.language});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerService>(
      builder: (context, player, _) {
        final isCurrent = player.currentStory?.id == story.id;
        final playing = isCurrent && player.isPlaying;
        final loading = isCurrent && player.isLoading;
        final minutes = story.durationLabel.replaceAll(' min', '');
        return Semantics(
          button: true,
          label: playing
              ? language.pick('Pause', 'روکیں')
              : language.pick('Play ${story.title}', '${story.title} سنیں'),
          child: Material(
            color: StoryWindow.lantern,
            borderRadius: BorderRadius.circular(100),
            elevation: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: () => isCurrent
                  ? player.togglePlayPause()
                  : player.playStory(story),
              child: Container(
                height: 54,
                padding: const EdgeInsetsDirectional.fromSTEB(7, 0, 20, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: StoryWindow.lantern.withValues(alpha: 0.4),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: StoryWindow.night,
                        shape: BoxShape.circle,
                      ),
                      child: loading
                          ? const Padding(
                              padding: EdgeInsets.all(11),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: StoryWindow.lantern,
                              ),
                            )
                          : Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: StoryWindow.lantern,
                              size: 24,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      playing
                          ? language.pick('Pause', 'روکیں')
                          : language.pick('Play', 'سنیں'),
                      style: StoryType.label(
                        language,
                        size: 16,
                        weight: FontWeight.w800,
                        color: StoryWindow.night,
                      ),
                    ),
                    if (minutes.isNotEmpty && !playing)
                      Flexible(
                        child: Text(
                          language.pick(' · $minutes min', ' · $minutes منٹ'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: StoryType.label(
                            language,
                            size: 13,
                            weight: FontWeight.w700,
                            color: StoryWindow.night.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FavouriteButton extends StatelessWidget {
  final Story story;
  final StoryLanguage language;
  const _FavouriteButton({required this.story, required this.language});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.favoritesListenable(),
      builder: (context, _, __) {
        final on = StorageService.isFavorite(story.id);
        return _GlassCircle(
          icon: on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          iconColor: on ? const Color(0xFFFF7A9C) : Colors.white,
          label: on
              ? language.pick('Remove from favourites', 'پسندیدہ سے ہٹائیں')
              : language.pick('Add to favourites', 'پسندیدہ میں شامل کریں'),
          onTap: () => StorageService.toggleFavorite(story.id),
        );
      },
    );
  }
}

/// Frosted white-on-art surface for controls that sit on the illustration.
class _Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BoxShape shape;
  const _Glass({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: child,
    );
  }
}

class _GlassCircle extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final Color iconColor;
  const _GlassCircle({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 48,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: _Glass(
          shape: BoxShape.circle,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: iconColor, size: size * 0.42),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The sheet
// ---------------------------------------------------------------------------

class _Sheet extends StatelessWidget {
  final StoryLanguage language;
  const _Sheet({required this.language});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final values = StoryData.seriesIn(StoryCategory.moral, language: language);
    final prophets = StoryData.seriesIn(
      StoryCategory.prophets,
      language: language,
    );

    return Container(
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: StoryWindow.night.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: 9, bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: c.outlineVariant.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 13),
          _ContinueRow(language: language),
          _SectionHead(
            title: language.pick('Stories about…', 'کس بارے میں سنیں؟'),
            language: language,
          ),
          SizedBox(
            height: 158,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              itemCount: values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, i) =>
                  _ValueSticker(series: values[i], language: language),
            ),
          ),
          const SizedBox(height: 10),
          _SectionHead(
            title: language.pick(
              'Stories of the Prophets',
              'انبیاء کرام کے قصے',
            ),
            trailing: language.pick(
              '${prophets.length} series',
              '${prophets.length} سلسلے',
            ),
            language: language,
          ),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              itemCount: prophets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, i) => _ArchCard(series: prophets[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget? action;
  final StoryLanguage language;
  const _SectionHead({
    required this.title,
    required this.language,
    this.trailing,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: StoryType.heading(language, color: c.headline),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: StoryType.label(
                language,
                size: 12.5,
                weight: FontWeight.w700,
                color: c.primaryDeep,
              ),
            ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class _ContinueRow extends StatelessWidget {
  final StoryLanguage language;
  const _ContinueRow({required this.language});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.progressListenable(),
      builder: (context, _, __) {
        final items = StorageService.getResumable()
            .map((e) => (StoryData.byId(e.key), e.value))
            .where((t) => t.$1 != null)
            .take(6)
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        final c = context.colors;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionHead(
              title: language.pick(
                'Pick up where you left off',
                'جہاں چھوڑا تھا',
              ),
              language: language,
              action: TextButton(
                onPressed: () => _confirmClearProgress(context),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(
                  language.pick('Clear', 'صاف کریں'),
                  style: StoryType.label(
                    language,
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: c.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 158,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _ContinueCard(
                  story: items[i].$1!,
                  progress: items[i].$2,
                  language: language,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        );
      },
    );
  }

  Future<void> _confirmClearProgress(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear listening history?'),
        content: const Text(
          'This removes all "Continue Listening" positions. Favorites are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Clear', style: TextStyle(color: ctx.colors.error)),
          ),
        ],
      ),
    );
    if (ok == true) await StorageService.clearAllProgress();
  }
}

class _ContinueCard extends StatelessWidget {
  final Story story;
  final StoryProgress progress;
  final StoryLanguage language;
  const _ContinueCard({
    required this.story,
    required this.progress,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final series = StoryData.seriesOf(story);
    final left = progress.duration - progress.position;
    final mins = left <= Duration.zero ? 0 : (left.inSeconds / 60).ceil();
    return Semantics(
      button: true,
      label: language.pick(
        'Continue ${story.title}',
        '${story.title} جاری رکھیں',
      ),
      child: GestureDetector(
        onTap: () => openStory(context, story),
        child: SizedBox(
          width: 218,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 92,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(story.coverAsset, fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x000B1736), Color(0x990B1736)],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 10,
                        end: 52,
                        bottom: 12,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: LinearProgressIndicator(
                            value: progress.fraction,
                            minHeight: 4,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.35,
                            ),
                            color: Colors.white,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        end: 9,
                        bottom: 8,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 20,
                            color: StoryWindow.night,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                episodeName(story.title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: textDirectionOf(story.title),
                style: StoryType.label(
                  language,
                  size: 14,
                  weight: FontWeight.w700,
                  color: c.onSurface,
                ),
              ),
              Text(
                [
                  if (series != null) series.title,
                  language.pick('$mins min left', '$mins منٹ باقی'),
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StoryType.label(
                  language,
                  size: 12,
                  weight: FontWeight.w500,
                  color: c.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _valueNames = <String, (String, String)>{
  'kindness': ('Kindness', 'مہربانی'),
  'honesty': ('Honesty', 'سچائی'),
  'patience': ('Patience', 'صبر'),
  'gratitude': ('Gratitude', 'شکر'),
  'respect': ('Respect', 'احترام'),
  'fairness': ('Fairness', 'انصاف'),
};

/// A value as a round, colour-ringed sticker a pre-reader can pick by
/// picture.
class _ValueSticker extends StatelessWidget {
  final Series series;
  final StoryLanguage language;
  const _ValueSticker({required this.series, required this.language});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final key = StoryWindow.valueOf(series);
    final ring = StoryWindow.valueRing[key] ?? (c.primary, c.primaryDeep);
    final name = _valueNames[key];
    final label = name == null ? series.title : language.pick(name.$1, name.$2);
    // The deep end of the value's colour, darkened a touch so white text
    // reads on every one of them.
    final tone = Color.lerp(ring.$2, Colors.black, 0.12)!;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => openSeries(context, series),
        child: Container(
          width: 112,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: tone,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: StoryWindow.night.withValues(alpha: 0.24),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(series.coverAsset, fit: BoxFit.cover),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 22,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [tone.withValues(alpha: 0), tone],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StoryType.label(
                        language,
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The colour band under each prophet's poster, picked to sit with that
/// cover's palette. Keyed by the cover file, so English and Urdu share it.
const _posterTones = <String, Color>{
  'adam': Color(0xFF7A4B2A),
  'idris': Color(0xFF2E4A7A),
  'nuh': Color(0xFF1F4F6E),
  'hud': Color(0xFF8A5A1E),
  'salih': Color(0xFF6B3A5E),
  'ibrahim': Color(0xFF9A3B2A),
  'lut': Color(0xFF3D5A3A),
};

Color _posterTone(Series series) {
  final file = series.coverAsset.split('/').last.split('.').first;
  return _posterTones[file] ?? StoryWindow.night;
}

/// A prophet series as a poster: the whole square cover, which carries the
/// series title in its artwork, over a band in the series' own colour.
class _ArchCard extends StatelessWidget {
  final Series series;
  const _ArchCard({required this.series});

  @override
  Widget build(BuildContext context) {
    const width = 140.0;
    final tone = _posterTone(series);
    return Semantics(
      button: true,
      label: series.title,
      child: GestureDetector(
        onTap: () => openSeries(context, series),
        child: Container(
          width: width,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: tone,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: StoryWindow.night.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: width,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(series.coverAsset, fit: BoxFit.cover),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 30,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [tone.withValues(alpha: 0), tone],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      series.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: textDirectionOf(series.title),
                      style: AppTheme.body(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
