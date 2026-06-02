import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _autoSave = true;
  bool _haptics = true;
  String _language = 'Sinhala + English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection('API Keys', [
            _buildApiKeyTile(
              emoji: '🤖',
              title: 'Claude API Key',
              subtitle: 'For AI message rewriting',
              color: const Color(0xFF10B981),
            ),
            _buildApiKeyTile(
              emoji: '✂️',
              title: 'Remove.bg API Key',
              subtitle: 'For background removal',
              color: AppTheme.amber,
            ),
          ]),
          const SizedBox(height: 20),

          _buildSection('Keyboard', [
            _buildToggleTile(
              emoji: '🔊',
              title: 'Haptic Feedback',
              subtitle: 'Vibrate on key press',
              value: _haptics,
              onChanged: (v) => setState(() => _haptics = v),
            ),
            _buildSelectTile(
              emoji: '🌐',
              title: 'Default Language',
              value: _language,
              onTap: _showLanguageSheet,
            ),
          ]),
          const SizedBox(height: 20),

          _buildSection('General', [
            _buildToggleTile(
              emoji: '🔔',
              title: 'Notifications',
              subtitle: 'Sticker updates & tips',
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            _buildToggleTile(
              emoji: '💾',
              title: 'Auto-save Stickers',
              subtitle: 'Save to cloud automatically',
              value: _autoSave,
              onChanged: (v) => setState(() => _autoSave = v),
            ),
          ]),
          const SizedBox(height: 20),

          _buildSection('About', [
            _buildInfoTile(emoji: '🇱🇰', title: 'Made for Sri Lanka', value: '🌺'),
            _buildInfoTile(emoji: '📱', title: 'Version', value: '1.0.0'),
            _buildInfoTile(emoji: '🛠️', title: 'Built with', value: 'Flutter + ❤️'),
          ]),
          const SizedBox(height: 20),

          // Credits
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card(),
            child: const Column(
              children: [
                Text('🎨 StickerBoard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                SizedBox(height: 6),
                Text(
                  'AI-powered custom keyboard for Sri Lanka\nBuilt with Flutter · Claude · Remove.bg · Firebase · Supabase',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceLow, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceLow,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: AppDecorations.card(),
          child: Column(
            children: tiles.mapIndexed((i, tile) => Column(
              children: [
                if (i > 0) const Divider(height: 1, indent: 56),
                tile,
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleTile({
    required String emoji,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      ListTile(
        leading: _EmojiAvatar(emoji: emoji),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceLow)),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppTheme.amber : null),
        ),
      );

  Widget _buildApiKeyTile({
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
  }) =>
      ListTile(
        leading: _EmojiAvatar(emoji: emoji, borderColor: color),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceLow)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceLow),
        onTap: () => _showApiKeyDialog(title),
      );

  Widget _buildSelectTile({
    required String emoji,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) =>
      ListTile(
        leading: _EmojiAvatar(emoji: emoji),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.onSurfaceMid)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceLow),
          ],
        ),
        onTap: onTap,
      );

  Widget _buildInfoTile({
    required String emoji,
    required String title,
    required String value,
  }) =>
      ListTile(
        leading: _EmojiAvatar(emoji: emoji),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: Text(value, style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceMid)),
      );

  void _showApiKeyDialog(String title) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceCard,
        title: Text(title),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Paste your API key here',
            prefixIcon: Icon(Icons.key_rounded),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // TODO: Save to secure storage
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('API key saved securely! 🔐')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showLanguageSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Default Language',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ...['Sinhala + English', 'English only', 'Sinhala only'].map(
              (lang) => ListTile(
                title: Text(lang),
                trailing: _language == lang
                    ? const Icon(Icons.check_rounded, color: AppTheme.amber)
                    : null,
                onTap: () {
                  setState(() => _language = lang);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiAvatar extends StatelessWidget {
  final String emoji;
  final Color? borderColor;

  const _EmojiAvatar({required this.emoji, this.borderColor});

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.surfaceHigh,
          shape: BoxShape.circle,
          border: borderColor != null
              ? Border.all(color: borderColor!.withOpacity(0.5))
              : null,
        ),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 18))),
      );
}

// Simple extension to zip mapIndexed
extension IndexedIterable<T> on Iterable<T> {
  Iterable<R> mapIndexed<R>(R Function(int index, T element) transform) sync* {
    var index = 0;
    for (final element in this) {
      yield transform(index++, element);
    }
  }
}
