import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'models/story.dart';
import 'screens/about_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/parents_lock_screen.dart';
import 'screens/splash_screen.dart';
import 'services/ad_service.dart';
import 'services/audio_player_service.dart';
import 'services/premium_service.dart';
import 'services/storage_service.dart';
import 'services/theme_controller.dart';
import 'theme/app_theme.dart';
import 'theme/story_window.dart';
import 'widgets/ad_banner.dart';
import 'widgets/mini_player.dart';
import 'widgets/paywall_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fonts ship inside the app (assets/google_fonts), so typography is
  // identical offline and in release builds -- which hold no INTERNET
  // permission and therefore cannot fetch from fonts.google.com.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['google_fonts'], license);
  });

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await StorageService.init();
  await AudioPlayerService.instance.init();
  // Not awaited: Google Play can take a few seconds to answer, and the cached
  // entitlement is loaded straight away inside.
  unawaited(PremiumService.instance.init());
  // Child-directed, family-safe ads (Android/iOS only). Not awaited so a
  // slow ads SDK never holds up the first frame.
  unawaited(AdService.init());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AudioPlayerService>.value(
          value: AudioPlayerService.instance,
        ),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(),
        ),
        ChangeNotifierProvider<PremiumService>.value(
          value: PremiumService.instance,
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Qissora',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.mode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    LibraryScreen(),
    FaqScreen(),
    AboutScreen(),
    ParentsLockScreen(),
  ];

  StreamSubscription<Story>? _paywallSub;

  @override
  void initState() {
    super.initState();
    // The player asks for the paywall when a free preview ends or a locked
    // episode is tapped, from whichever screen is on top.
    _paywallSub = context.read<AudioPlayerService>().paywallRequests.listen((
      story,
    ) {
      if (mounted) showPaywall(context, story: story);
    });
  }

  @override
  void dispose() {
    _paywallSub?.cancel();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Keep the OS status bar icons readable in both themes.
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: c.isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: c.isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: c.surfaceLowest,
        systemNavigationBarIconBrightness: c.isDark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: c.background,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hidden once ads are removed; never shown on the full-screen
          // player or in Bedtime, which are pushed over this bar.
          const AdBanner(),
          const MiniPlayer(),
          // A floating bar: one rounded surface lifted off the page, the
          // active tab a navy pill with its name, the rest icons only.
          ColoredBox(
            color: c.background,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 10),
              child: Container(
                margin: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: c.surfaceLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: c.shadow.withValues(alpha: c.isDark ? 0.35 : 0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                // Labels follow the story language; the tab order stays put
                // so the bar doesn't shuffle when the language changes.
                child: ValueListenableBuilder(
                  valueListenable: StorageService.languageListenable(),
                  builder: (context, _, __) {
                    final lang = StorageService.getLanguage();
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _NavIcon(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home,
                          label: lang.pick('Home', 'ہوم'),
                          isActive: _selectedIndex == 0,
                          onTap: () => _onItemTapped(0),
                        ),
                        _NavIcon(
                          icon: Icons.auto_stories_outlined,
                          activeIcon: Icons.auto_stories,
                          label: lang.pick('Library', 'کہانیاں'),
                          isActive: _selectedIndex == 1,
                          onTap: () => _onItemTapped(1),
                        ),
                        _NavIcon(
                          icon: Icons.help_outline,
                          activeIcon: Icons.help,
                          label: lang.pick('FAQs', 'سوالات'),
                          isActive: _selectedIndex == 2,
                          onTap: () => _onItemTapped(2),
                        ),
                        _NavIcon(
                          icon: Icons.info_outline,
                          activeIcon: Icons.info,
                          label: lang.pick('About', 'تعارف'),
                          isActive: _selectedIndex == 3,
                          onTap: () => _onItemTapped(3),
                        ),
                        _NavIcon(
                          icon: Icons.lock_outline,
                          activeIcon: Icons.lock,
                          label: lang.pick('Parents', 'والدین'),
                          isActive: _selectedIndex == 4,
                          onTap: () => _onItemTapped(4),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isUrdu(String s) => s.runes.any((r) => r >= 0x0600 && r <= 0x06FF);

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pill = c.isDark ? StoryWindow.lantern : StoryWindow.night;
    final iconColor = isActive
        ? (c.isDark ? StoryWindow.night : StoryWindow.lantern)
        : c.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: isActive ? 14 : 12),
          decoration: BoxDecoration(
            color: isActive ? pill : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isActive ? activeIcon : icon, color: iconColor, size: 22),
              if (isActive) ...[
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    // Nastaleeq reads small next to Latin at the same size.
                    fontSize: _isUrdu(label) ? 15 : 13,
                    fontWeight: FontWeight.w800,
                    color: c.isDark ? StoryWindow.night : Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
