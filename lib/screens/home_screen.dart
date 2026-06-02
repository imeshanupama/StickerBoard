import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  static const _navItems = [
    NavigationDestination(icon: Icon(Icons.home_outlined),    selectedIcon: Icon(Icons.home_rounded),       label: 'Home'),
    NavigationDestination(icon: Icon(Icons.sticky_note_2_outlined), selectedIcon: Icon(Icons.sticky_note_2_rounded), label: 'Stickers'),
    NavigationDestination(icon: Icon(Icons.keyboard_outlined), selectedIcon: Icon(Icons.keyboard_rounded),  label: 'Keyboard'),
    NavigationDestination(icon: Icon(Icons.auto_fix_high_outlined), selectedIcon: Icon(Icons.auto_fix_high_rounded), label: 'AI'),
  ];

  void _onNavTap(int i) => setState(() => _navIndex = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _onNavTap,
        destinations: _navItems,
        height: 64,
        elevation: 0,
        backgroundColor: AppTheme.surfaceCard,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: AppDecorations.amberGlow(radius: 8),
              child: const Center(
                child: Text('🎨', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'StickerBoard',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.amber.withOpacity(0.3)),
              ),
              child: const Text(
                '🇱🇰 LK',
                style: TextStyle(fontSize: 11, color: AppTheme.amber),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      );

  Widget _buildBody() {
    switch (_navIndex) {
      case 0: return _buildHomeTab();
      case 1: return _buildQuickStickerTab();
      case 2: return _buildKeyboardTab();
      case 3: return _buildAITab();
      default: return _buildHomeTab();
    }
  }

  // ─── Home Tab ─────────────────────────────────────────────────────────────

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreetingCard(),
          const SizedBox(height: 24),
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _buildQuickActionsGrid(),
          const SizedBox(height: 24),
          const Text(
            'Recent Stickers',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _buildRecentStickers(),
          const SizedBox(height: 24),
          _buildSinhalaShowcase(),
        ],
      ),
    );
  }

  Widget _buildGreetingCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E1500), Color(0xFF2A1D00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.amber.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.amber.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ආයුබෝවන්! 👋',
                    style: TextStyle(
                      fontFamily: 'NotoSansSinhala',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.amber,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Welcome to StickerBoard',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.onSurfaceMid,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.push('/new-sticker'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10,
                      ),
                    ),
                    child: const Text('Create Sticker ✨'),
                  ),
                ],
              ),
            ),
            const Text('🎨', style: TextStyle(fontSize: 64)),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);

  Widget _buildQuickActionsGrid() => GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.45,
        children: [
          _QuickActionCard(
            emoji: '🖼️',
            title: 'New Sticker',
            subtitle: 'AI background removal',
            gradient: const [Color(0xFF1E1500), Color(0xFF2A1D00)],
            borderColor: AppTheme.amber,
            onTap: () => context.push('/new-sticker'),
          ),
          _QuickActionCard(
            emoji: '⌨️',
            title: 'Keyboard',
            subtitle: 'Sinhala phonetic',
            gradient: const [Color(0xFF0F1E2A), Color(0xFF0A1828)],
            borderColor: const Color(0xFF3B82F6),
            onTap: () => context.push('/keyboard'),
          ),
          _QuickActionCard(
            emoji: '🤖',
            title: 'AI Rewriter',
            subtitle: 'Formal / Funny / Savage',
            gradient: const [Color(0xFF0A1F15), Color(0xFF071810)],
            borderColor: const Color(0xFF10B981),
            onTap: () => context.push('/rewriter'),
          ),
          _QuickActionCard(
            emoji: '🎨',
            title: 'Emoji Mixer',
            subtitle: 'Combine two emojis',
            gradient: const [Color(0xFF1A0A1F), Color(0xFF13071A)],
            borderColor: const Color(0xFF8B5CF6),
            onTap: () => context.push('/emoji-mixer'),
          ),
        ],
      );

  Widget _buildRecentStickers() => SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 6,
          itemBuilder: (_, i) => Container(
            width: 90,
            height: 90,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.surfaceBorder),
            ),
            child: Center(
              child: Text(
                ['😀','😂','🔥','❤️','🌸','😎'][i],
                style: const TextStyle(fontSize: 42),
              ),
            ),
          ),
        ),
      );

  Widget _buildSinhalaShowcase() => Container(
        padding: const EdgeInsets.all(20),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '⌨️ Sinhala Phonetic Demo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            ...const [
              ('mama', 'මම'),
              ('kohomada', 'කොහොමද'),
              ('ayubowan', 'ආයුබෝවන්'),
              ('srilanka', 'ශ්‍රී ලංකා'),
            ].map((pair) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      pair.$1,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: AppTheme.onSurfaceMid,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.arrow_forward_rounded,
                        size: 16, color: AppTheme.amber),
                  ),
                  Text(
                    pair.$2,
                    style: const TextStyle(
                      fontFamily: 'NotoSansSinhala',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      );

  // ─── Other Tabs ─────────────────────────────────────────────────────────

  Widget _buildQuickStickerTab() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📚', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('Sticker Library',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.push('/stickers'),
              child: const Text('Open Library'),
            ),
          ],
        ),
      );

  Widget _buildKeyboardTab() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⌨️', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('Sinhala Keyboard',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.push('/keyboard'),
              child: const Text('Open Keyboard Demo'),
            ),
          ],
        ),
      );

  Widget _buildAITab() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🤖', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('AI Tools',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.push('/rewriter'),
              icon: const Text('✍️'),
              label: const Text('Message Rewriter'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/emoji-mixer'),
              icon: const Text('🎨'),
              label: const Text('Emoji Mixer'),
            ),
          ],
        ),
      );
}

// ─── Quick Action Card ────────────────────────────────────────────────────────
class _QuickActionCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final Color borderColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.onSurfaceMid,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(
          begin: const Offset(0.95, 0.95),
          curve: Curves.easeOut,
        );
  }
}
