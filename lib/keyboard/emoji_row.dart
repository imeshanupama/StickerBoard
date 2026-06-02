import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Horizontal scrollable emoji row shown at the top of the keyboard.
class EmojiRow extends StatelessWidget {
  final ValueChanged<String> onEmojiSelected;

  const EmojiRow({super.key, required this.onEmojiSelected});

  static const List<String> _emojis = [
    '😀','😂','🥹','😍','🤩','😎','🥳','😭','😤','🤔',
    '👍','❤️','🔥','✨','🎉','💯','🙏','😴','👋','🤝',
    '🌸','🌺','🌴','🦁','🐘','🦚','🎊','🎈','🍛','🍕',
    '🏏','⚽','🎭','🎵','🎶','📱','💻','🌍','🌙','⭐',
    // Sri Lanka specific
    '🇱🇰','🌺','🐘','🦚','🍛','🥥','🌴',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.surfaceBorder),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        itemCount: _emojis.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () => onEmojiSelected(_emojis[i]),
            child: Container(
              width: 40,
              height: 36,
              alignment: Alignment.center,
              child: Text(
                _emojis[i],
                style: const TextStyle(fontSize: 22),
              ),
            ),
          );
        },
      ),
    );
  }
}
