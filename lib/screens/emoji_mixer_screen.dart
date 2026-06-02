import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/emoji_kitchen_service.dart';
import '../theme/app_theme.dart';

class EmojiMixerScreen extends StatelessWidget {
  const EmojiMixerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Emoji Mixer'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A2E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Text('🎨 ', style: TextStyle(fontSize: 12)),
                Text('Emoji Kitchen',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8B5CF6))),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            EmojiKitchenPicker()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.05),
            const SizedBox(height: 24),
            _buildHowItWorks(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF13072A), Color(0xFF0D0520)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('🎨', style: TextStyle(fontSize: 32)),
                SizedBox(width: 12),
                Text('✨', style: TextStyle(fontSize: 20)),
                SizedBox(width: 12),
                Text('🔀', style: TextStyle(fontSize: 24)),
              ],
            ),
            SizedBox(height: 12),
            Text(
              'Combine Two Emojis',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onSurface),
            ),
            SizedBox(height: 4),
            Text(
              'Tap two emojis to create a unique hybrid sticker using Google Emoji Kitchen.',
              style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceMid, height: 1.5),
            ),
          ],
        ),
      );

  Widget _buildHowItWorks() => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💡 How it works',
              style:
                  TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...[
              ('1', 'Tap the first emoji from the grid'),
              ('2', 'Tap a second emoji to mix'),
              ('3', 'The combined sticker appears on the right'),
              ('4', 'Copy the URL to share anywhere'),
            ].map(
              (step) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B5CF6).withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color:
                                const Color(0xFF8B5CF6).withOpacity(0.5)),
                      ),
                      child: Center(
                        child: Text(
                          step.$1,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF8B5CF6)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.$2,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.onSurfaceMid),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
