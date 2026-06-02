import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

/// Google Emoji Kitchen API service.
/// Emoji Kitchen combines two emojis into a hybrid sticker.
/// API docs: https://github.com/googlefonts/noto-emoji (Kitchen combinations)
class EmojiKitchenService {
  EmojiKitchenService._();

  // Google's Emoji Kitchen base URL
  static const String _baseUrl =
      'https://www.gstatic.com/android/keyboard/emojikitchen';

  static final _dio = Dio();

  /// Returns the URL for the combined emoji sticker.
  /// [emoji1] and [emoji2] are the emoji characters (e.g., '😀', '🔥').
  static String? getCombinedUrl(String emoji1, String emoji2) {
    final code1 = _emojiToCodepoint(emoji1);
    final code2 = _emojiToCodepoint(emoji2);
    if (code1 == null || code2 == null) return null;

    // Try both orderings (Kitchen has specific supported pairs)
    return '$_baseUrl/20201001/u$code1/u${code1}_u$code2.png';
  }

  /// Returns a list of emoji characters that can be combined with [baseEmoji].
  static List<String> getCompatibleEmojis(String baseEmoji) {
    final code = _emojiToCodepoint(baseEmoji);
    if (code == null) return [];

    // Return the pre-known compatible set for common emojis
    return _compatibleMap[baseEmoji] ?? _defaultCompatible;
  }

  /// Validates that an emoji Kitchen combination exists by checking HTTP 200.
  static Future<bool> combinationExists(String emoji1, String emoji2) async {
    final url = getCombinedUrl(emoji1, emoji2);
    if (url == null) return false;

    try {
      final response = await _dio.head<dynamic>(url);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─── Codepoint conversion ────────────────────────────────────────────────

  static String? _emojiToCodepoint(String emoji) {
    try {
      final runes = emoji.runes.toList();
      if (runes.isEmpty) return null;
      return runes.first.toRadixString(16).toLowerCase();
    } catch (_) {
      return null;
    }
  }

  // ─── Pre-known compatible pairs ──────────────────────────────────────────

  static const List<String> _defaultCompatible = [
    '😀','😂','😍','🥰','😎','🤔','😭','😤','🎉','❤️',
    '🔥','✨','🌸','🌙','⭐','🎊','🐱','🐶','🦋','🌈',
  ];

  static const Map<String, List<String>> _compatibleMap = {
    '😀': ['😂','😍','🎉','🔥','✨','❤️','🌸','🌙','😎','🥳'],
    '❤️': ['😀','😍','🔥','✨','🌸','💯','😭','🙏','🎉','🌈'],
    '🔥': ['😀','❤️','💯','⭐','✨','😎','🎊','🌟','😤','🦁'],
    '🌸': ['😀','❤️','🌈','✨','🦋','🌙','🌺','💕','🌿','🎀'],
    '😂': ['😀','😭','😎','🤔','💀','🙃','😤','🤡','😹','🎭'],
  };
}

// ─── Emoji Kitchen Picker Widget ─────────────────────────────────────────────

class EmojiKitchenPicker extends StatefulWidget {
  const EmojiKitchenPicker({super.key});

  @override
  State<EmojiKitchenPicker> createState() => _EmojiKitchenPickerState();
}

class _EmojiKitchenPickerState extends State<EmojiKitchenPicker> {
  String? _emoji1;
  String? _emoji2;
  String? _combinedUrl;
  bool _loading = false;

  static const List<String> _grid = [
    '😀','😂','😍','🥰','😎','🤔','😭','😤','🎉','❤️',
    '🔥','✨','🌸','🌙','⭐','🎊','🐱','🐶','🦋','🌈',
    '🍕','🍛','🥥','🌴','🦁','🐘','🦚','🇱🇰','🏏','⚽',
    '🎵','🎶','🌺','💯','🙏','😴','👋','🤝','😹','🎭',
  ];

  Future<void> _tryMix() async {
    if (_emoji1 == null || _emoji2 == null) return;
    setState(() => _loading = true);

    final url = EmojiKitchenService.getCombinedUrl(_emoji1!, _emoji2!);
    setState(() {
      _combinedUrl = url;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selection display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _EmojiSlot(emoji: _emoji1, label: 'First'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('+', style: TextStyle(fontSize: 28, color: Colors.white54)),
              ),
              _EmojiSlot(emoji: _emoji2, label: 'Second'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('=', style: TextStyle(fontSize: 28, color: Colors.white54)),
              ),
              _loading
                  ? const SizedBox(
                      width: 56,
                      height: 56,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : _ResultSlot(url: _combinedUrl),
            ],
          ),

          const SizedBox(height: 16),

          // Emoji grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: _grid.length,
            itemBuilder: (_, i) {
              final emoji = _grid[i];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (_emoji1 == null) {
                      _emoji1 = emoji;
                    } else if (_emoji2 == null) {
                      _emoji2 = emoji;
                      _tryMix();
                    } else {
                      _emoji1 = emoji;
                      _emoji2 = null;
                      _combinedUrl = null;
                    }
                  });
                },
                child: Text(emoji, style: const TextStyle(fontSize: 28)),
              );
            },
          ),

          if (_combinedUrl != null) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _combinedUrl!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sticker URL copied!')),
                );
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy Sticker URL'),
            ),
          ],
        ],
      );
}

class _EmojiSlot extends StatelessWidget {
  final String? emoji;
  final String label;
  const _EmojiSlot({this.emoji, required this.label});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF252525),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF333333)),
            ),
            child: emoji != null
                ? Text(emoji!, style: const TextStyle(fontSize: 32))
                : const Icon(Icons.add, color: Colors.white30),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      );
}

class _ResultSlot extends StatelessWidget {
  final String? url;
  const _ResultSlot({this.url});

  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFF252525),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF333333)),
        ),
        child: url != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.network(url!, fit: BoxFit.contain),
              )
            : const Icon(Icons.auto_awesome, color: Colors.amber, size: 32),
      );
}
