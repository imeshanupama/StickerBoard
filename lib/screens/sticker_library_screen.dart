import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../models/sticker.dart';
import '../theme/app_theme.dart';

/// Full sticker library screen with category tabs, grid, and search.
class StickerLibraryScreen extends StatefulWidget {
  const StickerLibraryScreen({super.key});

  @override
  State<StickerLibraryScreen> createState() => _StickerLibraryScreenState();
}

class _StickerLibraryScreenState extends State<StickerLibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Simulated sticker data (in production this comes from Supabase/Firestore)
  final List<Sticker> _stickers = _generateMockStickers();

  static List<Sticker> _generateMockStickers() {
    final emojis = ['😀','😂','😍','🥰','😎','🤔','😭','😤',
                    '🎉','❤️','🔥','✨','🌸','🌙','⭐','🎊',
                    '🇱🇰','🐘','🦚','🍛','🥥','🌴','🏏','⚽'];
    final categories = StickerCategory.values
        .where((c) => c != StickerCategory.recent)
        .toList();

    return List.generate(emojis.length, (i) => Sticker(
      name: 'sticker_$i',
      category: categories[i % categories.length],
      tags: [categories[i % categories.length].name],
      useCount: (emojis.length - i),
    )..lastUsedAt = i < 6 ? DateTime.now().subtract(Duration(hours: i)) : null);
  }

  List<StickerCategory> get _categories => [
    StickerCategory.recent,
    StickerCategory.custom,
    StickerCategory.srilanka,
    StickerCategory.expressions,
    StickerCategory.greetings,
    StickerCategory.nature,
    StickerCategory.food,
    StickerCategory.sports,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _searchController.addListener(
        () => setState(() => _searchQuery = _searchController.text));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Sticker> _filteredStickers(StickerCategory category) {
    var list = _stickers;

    // Filter by category
    if (category == StickerCategory.recent) {
      list = list
          .where((s) => s.lastUsedAt != null)
          .toList()
        ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
    } else {
      list = list.where((s) => s.category == category).toList();
    }

    // Filter by search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) =>
          s.name.toLowerCase().contains(q) ||
          s.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Sticker Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.amber),
            onPressed: () => context.push('/new-sticker'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search stickers…',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                ),
              ),

              // Category tabs
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                indicatorColor: AppTheme.amber,
                indicatorWeight: 2.5,
                labelColor: AppTheme.amber,
                unselectedLabelColor: AppTheme.onSurfaceLow,
                tabs: _categories.map((cat) => Tab(
                  text: '${cat.emoji} ${cat.displayName}',
                )).toList(),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _categories
            .map((cat) => _StickerGrid(
                  stickers: _filteredStickers(cat),
                  onStickerTap: _onStickerTap,
                  onStickerLongPress: _onStickerLongPress,
                ))
            .toList(),
      ),
    );
  }

  void _onStickerTap(Sticker sticker) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _StickerActionSheet(sticker: sticker),
    );
  }

  void _onStickerLongPress(Sticker sticker) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceCard,
        title: const Text('Delete Sticker?'),
        content: Text('Remove "${sticker.name}" from your library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _stickers.remove(sticker));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sticker deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Sticker Grid ─────────────────────────────────────────────────────────────
class _StickerGrid extends StatelessWidget {
  final List<Sticker> stickers;
  final ValueChanged<Sticker> onStickerTap;
  final ValueChanged<Sticker> onStickerLongPress;

  const _StickerGrid({
    required this.stickers,
    required this.onStickerTap,
    required this.onStickerLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (stickers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🗂️', style: TextStyle(fontSize: 56)),
            SizedBox(height: 16),
            Text('No stickers here yet',
                style: TextStyle(fontSize: 16, color: AppTheme.onSurfaceMid)),
            SizedBox(height: 8),
            Text('Create your first sticker →',
                style: TextStyle(fontSize: 13, color: AppTheme.amber)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: stickers.length,
      itemBuilder: (_, i) {
        final sticker = stickers[i];
        return GestureDetector(
          onTap: () => onStickerTap(sticker),
          onLongPress: () => onStickerLongPress(sticker),
          child: _StickerCell(sticker: sticker, index: i),
        );
      },
    );
  }
}

class _StickerCell extends StatelessWidget {
  final Sticker sticker;
  final int index;

  const _StickerCell({required this.sticker, required this.index});

  // Emoji palette for mock stickers
  static const _mockEmojis = [
    '😀','😂','😍','🥰','😎','🤔','😭','😤',
    '🎉','❤️','🔥','✨','🌸','🌙','⭐','🎊',
    '🇱🇰','🐘','🦚','🍛','🥥','🌴','🏏','⚽',
  ];

  @override
  Widget build(BuildContext context) {
    final emoji = _mockEmojis[index % _mockEmojis.length];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Stack(
        children: [
          Center(
            child: sticker.localPath != null
                ? Image.file(File(sticker.localPath!), fit: BoxFit.contain)
                : Text(emoji, style: const TextStyle(fontSize: 48)),
          ),
          if (sticker.useCount > 0)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.amber.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${sticker.useCount}×',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A0F00),
                  ),
                ),
              ),
            ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 40))
        .fadeIn(duration: 300.ms)
        .scale(
          begin: const Offset(0.85, 0.85),
          duration: 300.ms,
          curve: Curves.easeOutBack,
        );
  }
}

// ─── Sticker Action Sheet ─────────────────────────────────────────────────────
class _StickerActionSheet extends StatelessWidget {
  final Sticker sticker;
  const _StickerActionSheet({required this.sticker});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppTheme.surfaceBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text('😀', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 8),
          Text(sticker.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            '${sticker.category.emoji} ${sticker.category.displayName} · Used ${sticker.useCount}×',
            style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceMid),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sticker shared! 🚀')),
                    );
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard! 📋')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy'),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}
