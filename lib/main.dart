import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
// firebase_core removed — uncomment in pubspec.yaml + re-add when ready
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/keyboard_screen.dart';
import 'screens/sticker_library_screen.dart';
import 'screens/image_to_sticker_screen.dart';
import 'screens/message_rewriter_screen.dart';
import 'screens/emoji_mixer_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';

// ─── API Keys (replace with your actual keys) ────────────────────────────────
const kRemoveBgApiKey  = 'YOUR_REMOVE_BG_API_KEY';
const kClaudeApiKey    = 'YOUR_CLAUDE_API_KEY';
const kSupabaseUrl     = 'YOUR_SUPABASE_URL';
const kSupabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Firebase init disabled — add firebase_* to pubspec.yaml + run flutterfire configure to re-enable
  // try { await Firebase.initializeApp(); } catch (_) {}

  // Supabase init
  try {
    await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseAnonKey);
  } catch (_) {
    debugPrint('Supabase not configured – running without Supabase.');
  }

  runApp(const StickerBoardApp());
}

// ─── Router ───────────────────────────────────────────────────────────────────
final _router = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: '/home',       builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/keyboard',   builder: (_, __) => const KeyboardScreen()),
    GoRoute(path: '/stickers',   builder: (_, __) => const StickerLibraryScreen()),
    GoRoute(path: '/new-sticker',builder: (_, __) => const ImageToStickerScreen()),
    GoRoute(path: '/rewriter',   builder: (_, __) => const MessageRewriterScreen()),
    GoRoute(path: '/emoji-mixer',builder: (_, __) => const EmojiMixerScreen()),
    GoRoute(path: '/settings',   builder: (_, __) => const SettingsScreen()),
  ],
);

// ─── Root App ─────────────────────────────────────────────────────────────────
class StickerBoardApp extends StatelessWidget {
  const StickerBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StickerBoard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
