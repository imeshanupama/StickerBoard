import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/sticker.dart';
import '../theme/app_theme.dart';

/// Reusable sticker grid widget with animated cells.
/// Can be used in the library, keyboard panel, and anywhere else.
class StickerGrid extends StatelessWidget {
  final List<Sticker> stickers;
  final int crossAxisCount;
  final ValueChanged<Sticker>? onStickerTap;
  final ValueChanged<Sticker>? onStickerLongPress;
  final bool showUsageCount;
  final bool showCategory;
  final double cellSpacing;

  const StickerGrid({
    super.key,
    required this.stickers,
    this.crossAxisCount = 3,
    this.onStickerTap,
    this.onStickerLongPress,
    this.showUsageCount = true,
    this.showCategory = false,
    this.cellSpacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    if (stickers.isEmpty) {
      return const _EmptyState();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(4),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: cellSpacing,
        crossAxisSpacing: cellSpacing,
      ),
      itemCount: stickers.length,
      itemBuilder: (_, i) {
        final sticker = stickers[i];
        return _StickerCell(
          sticker: sticker,
          index: i,
          showUsageCount: showUsageCount,
          showCategory: showCategory,
          onTap: onStickerTap != null ? () => onStickerTap!(sticker) : null,
          onLongPress: onStickerLongPress != null
              ? () => onStickerLongPress!(sticker)
              : null,
        );
      },
    );
  }
}

// ─── Sticker Cell ─────────────────────────────────────────────────────────────
class _StickerCell extends StatefulWidget {
  final Sticker sticker;
  final int index;
  final bool showUsageCount;
  final bool showCategory;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _StickerCell({
    required this.sticker,
    required this.index,
    required this.showUsageCount,
    required this.showCategory,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<_StickerCell> createState() => _StickerCellState();
}

class _StickerCellState extends State<_StickerCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressAnim;
  late Animation<double> _scaleAnim;

  static const _mockEmojis = [
    '😀','😂','😍','🥰','😎','🤔','😭','😤',
    '🎉','❤️','🔥','✨','🌸','🌙','⭐','🎊',
    '🇱🇰','🐘','🦚','🍛','🥥','🌴','🏏','⚽',
  ];

  @override
  void initState() {
    super.initState();
    _pressAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressAnim, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emoji = _mockEmojis[widget.index % _mockEmojis.length];

    return GestureDetector(
      onTapDown: (_) => _pressAnim.forward(),
      onTapUp: (_) => _pressAnim.reverse(),
      onTapCancel: () => _pressAnim.reverse(),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.surfaceBorder),
          ),
          child: Stack(
            children: [
              Center(
                child: widget.sticker.localPath != null
                    ? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.file(
                          File(widget.sticker.localPath!),
                          fit: BoxFit.contain,
                        ),
                      )
                    : widget.sticker.remoteUrl != null
                        ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.network(
                              widget.sticker.remoteUrl!,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Text(emoji, style: const TextStyle(fontSize: 48)),
              ),

              // Usage count badge
              if (widget.showUsageCount && widget.sticker.useCount > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.amber.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${widget.sticker.useCount}×',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A0F00),
                      ),
                    ),
                  ),
                ),

              // Category badge
              if (widget.showCategory)
                Positioned(
                  bottom: 4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.sticker.category.displayName,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppTheme.onSurfaceMid,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: widget.index * 35))
        .fadeIn(duration: 250.ms)
        .scale(
          begin: const Offset(0.8, 0.8),
          duration: 300.ms,
          curve: Curves.easeOutBack,
        );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🗂️', style: TextStyle(fontSize: 56)),
              SizedBox(height: 16),
              Text(
                'No stickers here yet',
                style: TextStyle(
                    fontSize: 16, color: AppTheme.onSurfaceMid),
              ),
              SizedBox(height: 6),
              Text(
                'Create your first sticker ✨',
                style: TextStyle(fontSize: 13, color: AppTheme.amber),
              ),
            ],
          ),
        ),
      );
}
