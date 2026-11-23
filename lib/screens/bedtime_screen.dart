import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/series.dart';
import '../models/story.dart';
import '../models/story_data.dart';
import '../services/audio_player_service.dart';
import '../services/premium_service.dart';
import '../services/storage_service.dart';
import '../theme/story_window.dart';
import '../theme/text_direction.dart';

void openBedtime(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => const BedtimeScreen(),
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// How long [story] plays for this listener: the free preview for a free
/// listener, the whole episode otherwise. Zero when it has no captions.
Duration playableLength(Story story, PremiumService premium) {
  if (story.captions.isEmpty) return Duration.zero;
  return premium.previewEnd(story) ?? story.captions.last.end;
}

/// Tonight's list: a few short stories the child can actually play and has
/// not finished, one per series so the evening has some variety. A story
/// left part-way through goes first.
List<Story> buildBedtimeList(
  StoryLanguage language,
  PremiumService premium, {
  int count = 3,
  Duration longest = const Duration(minutes: 9),
}) {
  final candidates = <Story>[];
  for (final series in StoryData.seriesInLanguage(language)) {
    for (final story in series.episodes) {
      if (premium.isLocked(story)) continue;
      if (StorageService.getProgress(story.id)?.completed ?? false) continue;
      final length = playableLength(story, premium);
      if (length == Duration.zero || length > longest) continue;
      candidates.add(story);
      break; // the next unfinished, playable episode of each series
    }
  }
  int rank(Story s) =>
      (StorageService.getProgress(s.id)?.isResumable ?? false) ? 0 : 1;
  candidates.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    return playableLength(a, premium).compareTo(playableLength(b, premium));
  });
  return candidates.take(count).toList();
}

/// Bedtime mode: a ritual, not a feed.
///
/// No tab bar and no shelves — only tonight's short list, one play button and
/// the sleep timer. The list plays through on its own and then stops.
class BedtimeScreen extends StatefulWidget {
  const BedtimeScreen({super.key});

  @override
  State<BedtimeScreen> createState() => _BedtimeScreenState();
}

class _BedtimeScreenState extends State<BedtimeScreen> {
  late final StoryLanguage _language = StorageService.getLanguage();
  late final List<Story> _list = buildBedtimeList(
    _language,
    context.read<PremiumService>(),
  );

  /// While a story from tonight's list is playing, the next one is the next
  /// on the list rather than the next episode of its series; the list's end
  /// is where playback stops.
  void _armPlaylist(AudioPlayerService player) {
    final ids = _list.map((s) => s.id).toList();
    final list = List<Story>.of(_list);
    player.nextStoryOf = (finished) {
      final i = ids.indexOf(finished.id);
      if (i < 0) return StoryData.nextAfter(finished);
      return i + 1 < list.length ? list[i + 1] : null;
    };
  }

  void _play(AudioPlayerService player) {
    final current = player.currentStory;
    if (current != null && _list.any((s) => s.id == current.id)) {
      player.togglePlayPause();
      return;
    }
    _armPlaylist(player);
    player.playStory(_list.first);
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();
    final player = context.watch<AudioPlayerService>();
    final lang = _language;
    final total = _list.fold<Duration>(
      Duration.zero,
      (sum, s) => sum + playableLength(s, premium),
    );
    final currentIndex = _list.indexWhere(
      (s) => s.id == player.currentStory?.id,
    );
    final inList = currentIndex >= 0;
    final done = inList
        ? _list
                  .take(currentIndex)
                  .fold<Duration>(
                    Duration.zero,
                    (sum, s) => sum + playableLength(s, premium),
                  ) +
              player.position
        : Duration.zero;
    final fraction = total > Duration.zero
        ? (done.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final top = MediaQuery.paddingOf(context).top;
    final size = MediaQuery.sizeOf(context);
    final windowHeight = (size.height * 0.3).clamp(200.0, 270.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: StoryWindow.night,
      ),
      child: Directionality(
        textDirection: lang.direction,
        child: Scaffold(
          backgroundColor: StoryWindow.night,
          body: Stack(
            children: [
              const Positioned.fill(child: _NightSky()),
              ListView(
                padding: EdgeInsets.fromLTRB(22, top + 10, 22, 28),
                children: [
                  _Header(language: lang),
                  const SizedBox(height: 14),
                  Center(child: _Window(height: windowHeight)),
                  const SizedBox(height: 18),
                  Text(
                    lang.pick(
                      'Good night, ${StorageService.getChildName()}',
                      'شب بخیر، ${StorageService.getChildName()}',
                    ),
                    textAlign: TextAlign.center,
                    style: StoryType.label(
                      lang,
                      size: 13.5,
                      weight: FontWeight.w500,
                      color: StoryWindow.nightMuted,
                    ),
                  ),
                  Text(
                    _title(lang, _list.length),
                    textAlign: TextAlign.center,
                    style: StoryType.title(lang, size: 28),
                  ),
                  const SizedBox(height: 22),
                  if (_list.isEmpty)
                    _AllDone(language: lang)
                  else ...[
                    _Dial(
                      language: lang,
                      count: _list.length,
                      minutes: (total.inSeconds / 60).ceil(),
                      fraction: fraction,
                      playing: inList && player.isPlaying,
                      loading: inList && player.isLoading,
                      onTap: () => _play(player),
                    ),
                    const SizedBox(height: 22),
                    _SleepTimer(language: lang, player: player),
                    const SizedBox(height: 22),
                    _ListHead(language: lang, player: player),
                    for (var i = 0; i < _list.length; i++)
                      _ListRow(
                        story: _list[i],
                        language: lang,
                        length: playableLength(_list[i], premium),
                        now: i == currentIndex,
                        playing: i == currentIndex && player.isPlaying,
                        onTap: () {
                          _armPlaylist(player);
                          player.playStory(_list[i]);
                        },
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _title(StoryLanguage lang, int n) => switch (n) {
    0 => lang.pick('All caught up', 'سب کہانیاں سن لیں'),
    1 => lang.pick('One story, then sleep', 'ایک کہانی، پھر نیند'),
    2 => lang.pick('Two stories, then sleep', 'دو کہانیاں، پھر نیند'),
    _ => lang.pick('Three stories, then sleep', 'تین کہانیاں، پھر نیند'),
  };
}

class _Header extends StatelessWidget {
  final StoryLanguage language;
  const _Header({required this.language});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.nightlight_round,
          size: 15,
          color: StoryWindow.lanternSoft,
        ),
        const SizedBox(width: 7),
        Text(
          language.pick('BEDTIME', 'سونے کا وقت'),
          style: StoryType.label(
            language,
            size: 13,
            weight: FontWeight.w800,
            color: StoryWindow.lanternSoft,
          ).copyWith(letterSpacing: language.isUrdu ? 0 : 1.1),
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: language.pick('Leave bedtime mode', 'سونے کا وقت بند کریں'),
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Text(
                language.pick('Leave', 'واپس'),
                style: StoryType.label(
                  language,
                  size: 12.5,
                  weight: FontWeight.w700,
                  color: StoryWindow.nightText,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Imaan & Akhlaq on their cloud, in the arch, with a lantern glow behind.
class _Window extends StatelessWidget {
  final double height;
  const _Window({required this.height});

  @override
  Widget build(BuildContext context) {
    final width = height * 0.82;
    return SizedBox(
      width: width + 80,
      height: height + 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  StoryWindow.lantern.withValues(alpha: 0.26),
                  StoryWindow.lantern.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(width / 2),
                bottom: const Radius.circular(26),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: 4,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x73000000),
                  blurRadius: 60,
                  offset: Offset(0, 30),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(width / 2 - 4),
                bottom: const Radius.circular(22),
              ),
              // The splash art is tall and carries the logo at the bottom;
              // the window shows the characters, not the lettering.
              child: OverflowBox(
                maxHeight: double.infinity,
                alignment: const Alignment(0, -0.55),
                child: Image.asset(
                  'assets/images/splash_illustration.webp',
                  width: width * 1.55,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dial extends StatelessWidget {
  final StoryLanguage language;
  final int count;
  final int minutes;
  final double fraction;
  final bool playing;
  final bool loading;
  final VoidCallback onTap;
  const _Dial({
    required this.language,
    required this.count,
    required this.minutes,
    required this.fraction,
    required this.playing,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget side(String value, String label) => SizedBox(
      width: 70,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: StoryType.label(
              language,
              size: 11.5,
              weight: FontWeight.w700,
              color: StoryWindow.nightMuted,
            ),
          ),
        ],
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        side('$count', language.pick('stories', 'کہانیاں')),
        const SizedBox(width: 22),
        Semantics(
          button: true,
          label: playing
              ? language.pick('Pause', 'روکیں')
              : language.pick('Play tonight’s list', 'آج رات کی کہانیاں سنیں'),
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _RingPainter(fraction),
                child: Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: StoryWindow.lantern,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: StoryWindow.lantern.withValues(alpha: 0.35),
                          blurRadius: 40,
                        ),
                      ],
                    ),
                    child: loading
                        ? const Padding(
                            padding: EdgeInsets.all(28),
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: StoryWindow.night,
                            ),
                          )
                        : Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 44,
                            color: StoryWindow.night,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 22),
        side('$minutes', language.pick('minutes', 'منٹ')),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  _RingPainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect.deflate(3),
      0,
      math.pi * 2,
      false,
      stroke..color = Colors.white.withValues(alpha: 0.12),
    );
    if (fraction > 0) {
      canvas.drawArc(
        rect.deflate(3),
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        stroke..color = StoryWindow.lantern,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

class _SleepTimer extends StatelessWidget {
  final StoryLanguage language;
  final AudioPlayerService player;
  const _SleepTimer({required this.language, required this.player});

  @override
  Widget build(BuildContext context) {
    final active = player.sleepTimerDuration;
    final options = <(int?, String)>[
      (null, language.pick('End of list', 'آخر تک')),
      (10, language.pick('10 min', '10 منٹ')),
      (20, language.pick('20 min', '20 منٹ')),
      (30, language.pick('30 min', '30 منٹ')),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          for (final (minutes, label) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: active?.inMinutes == minutes,
                label: language.pick(
                  'Sleep timer: $label',
                  'سلیپ ٹائمر: $label',
                ),
                child: GestureDetector(
                  onTap: () => player.setSleepTimer(
                    minutes == null ? null : Duration(minutes: minutes),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: active?.inMinutes == minutes
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StoryType.label(
                        language,
                        size: 12.5,
                        weight: FontWeight.w800,
                        color: active?.inMinutes == minutes
                            ? StoryWindow.night
                            : StoryWindow.nightText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ListHead extends StatelessWidget {
  final StoryLanguage language;
  final AudioPlayerService player;
  const _ListHead({required this.language, required this.player});

  @override
  Widget build(BuildContext context) {
    final style = StoryType.label(
      language,
      size: 12,
      weight: FontWeight.w800,
      color: StoryWindow.nightMuted,
    ).copyWith(letterSpacing: language.isUrdu ? 0 : 0.9);
    final remaining = player.sleepTimerRemaining;
    final mm = remaining.inMinutes;
    final ss = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            language.pick('TONIGHT’S LIST', 'آج رات کی فہرست'),
            style: style,
          ),
          const Spacer(),
          Text(
            player.isSleepTimerActive
                ? language.pick('Sleep in $mm:$ss', '$mm:$ss میں نیند')
                : language.pick(
                    'Stops after the last one',
                    'آخری کے بعد رک جائے گی',
                  ),
            style: style.copyWith(letterSpacing: 0),
          ),
        ],
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  final Story story;
  final StoryLanguage language;
  final Duration length;
  final bool now;
  final bool playing;
  final VoidCallback onTap;
  const _ListRow({
    required this.story,
    required this.language,
    required this.length,
    required this.now,
    required this.playing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final series = StoryData.seriesOf(story);
    final number = episodeNumber(story.title);
    final mins = (length.inSeconds / 60).ceil();
    return Semantics(
      button: true,
      label: story.title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  story.coverAsset,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episodeName(story.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: textDirectionOf(story.title),
                      style: StoryType.label(
                        language,
                        size: 14,
                        weight: FontWeight.w700,
                        color: now ? StoryWindow.lanternSoft : Colors.white,
                      ),
                    ),
                    Text(
                      [
                        if (series != null) series.title,
                        if (number != null)
                          language.pick('Ep $number', 'قسط $number'),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StoryType.label(
                        language,
                        size: 11.5,
                        weight: FontWeight.w500,
                        color: StoryWindow.nightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (playing) const _Bars(),
              const SizedBox(width: 10),
              Text(
                language.pick('$mins min', '$mins منٹ'),
                style: StoryType.label(
                  language,
                  size: 12,
                  weight: FontWeight.w700,
                  color: StoryWindow.nightText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small, slow "now playing" equaliser.
class _Bars extends StatefulWidget {
  const _Bars();

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 3,
              height:
                  4 +
                  8 * (0.5 + 0.5 * math.sin((_c.value + i / 3) * math.pi * 2)),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: StoryWindow.lantern,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class _AllDone extends StatelessWidget {
  final StoryLanguage language;
  const _AllDone({required this.language});

  @override
  Widget build(BuildContext context) {
    return Text(
      language.pick(
        'Every short story is finished. Pick any story from Home to hear it again.',
        'سب چھوٹی کہانیاں سن لی گئی ہیں۔ دوبارہ سننے کے لیے ہوم سے کوئی بھی کہانی چنیں۔',
      ),
      textAlign: TextAlign.center,
      style: StoryType.label(
        language,
        size: 14,
        weight: FontWeight.w500,
        color: StoryWindow.nightText,
      ),
    );
  }
}

/// Deep navy with a soft blue glow and scattered stars.
class _NightSky extends StatelessWidget {
  const _NightSky();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070F26), Color(0xFF10234F), StoryWindow.night],
          stops: [0, 0.55, 1],
        ),
      ),
      child: CustomPaint(painter: _StarsPainter()),
    );
  }
}

class _StarsPainter extends CustomPainter {
  static const _stars = [
    (0.12, 0.10, 1.4),
    (0.28, 0.24, 1.0),
    (0.84, 0.12, 1.8),
    (0.70, 0.30, 1.0),
    (0.92, 0.48, 1.2),
    (0.06, 0.46, 1.0),
    (0.18, 0.66, 1.2),
    (0.88, 0.72, 1.0),
    (0.50, 0.05, 1.0),
    (0.40, 0.88, 1.1),
    (0.62, 0.58, 0.9),
    (0.95, 0.90, 1.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF2B4FA0).withValues(alpha: 0.9),
              const Color(0xFF2B4FA0).withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width / 2, size.height * 0.24),
              radius: size.width * 0.75,
            ),
          );
    canvas.drawRect(Offset.zero & size, glow);
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.75);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), r, dot);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => false;
}
