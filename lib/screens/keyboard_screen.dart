import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../keyboard/keyboard_view.dart';
import '../keyboard/emoji_row.dart';
import '../theme/app_theme.dart';

/// Demo screen that showcases the custom Sinhala keyboard.
class KeyboardScreen extends StatefulWidget {
  const KeyboardScreen({super.key});

  @override
  State<KeyboardScreen> createState() => _KeyboardScreenState();
}

class _KeyboardScreenState extends State<KeyboardScreen> {
  String _composedText = '';
  bool _showKeyboard = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Sinhala Keyboard Demo'),
        actions: [
          IconButton(
            icon: Icon(_showKeyboard ? Icons.keyboard_hide : Icons.keyboard),
            onPressed: () => setState(() => _showKeyboard = !_showKeyboard),
          ),
        ],
      ),
      body: Column(
        children: [
          // "Chat" message display area
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Instructions card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppDecorations.card(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '💡 How to type Sinhala',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      ...[
                        'Switch to සිං mode',
                        'Type English phonetically: mama → මම',
                        'Tap word prediction bubbles above keyboard',
                        'Press space to commit the word',
                        'Tap EN to switch back to English',
                      ].map(
                        (tip) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(right: 10, top: 1),
                                decoration: const BoxDecoration(
                                  color: AppTheme.amber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.onSurfaceMid,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 20),

                // Message bubble
                if (_composedText.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.amberGradient,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomLeft: Radius.circular(18),
                          bottomRight: Radius.circular(4),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.amber.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _composedText.startsWith('http') && (_composedText.endsWith('.png') || _composedText.contains('emojikitchen') || _composedText.contains('stickers'))
                          ? Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Image.network(
                                _composedText,
                                height: 120,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => SelectableText(
                                  _composedText,
                                  style: const TextStyle(
                                    fontFamily: 'NotoSansSinhala',
                                    fontSize: 16,
                                    color: Color(0xFF1A0F00),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          : _composedText.contains('/stickers/')
                              ? Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Image.file(
                                    File(_composedText),
                                    height: 120,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => SelectableText(
                                      _composedText,
                                      style: const TextStyle(
                                        fontFamily: 'NotoSansSinhala',
                                        fontSize: 16,
                                        color: Color(0xFF1A0F00),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                              : SelectableText(
                                  _composedText,
                                  style: const TextStyle(
                                    fontFamily: 'NotoSansSinhala',
                                    fontSize: 18,
                                    color: Color(0xFF1A0F00),
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                  ),
                                ),
                    ),
                  ).animate().fadeIn().scale(
                        begin: const Offset(0.95, 0.95),
                        alignment: Alignment.centerRight,
                      ),

                if (_composedText.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          const Text('⌨️',
                              style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          const Text(
                            'Start typing below…',
                            style: TextStyle(color: AppTheme.onSurfaceLow),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Text display bar above keyboard
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceCard,
              border: Border(top: BorderSide(color: AppTheme.surfaceBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _composedText.startsWith('http')
                      ? const Row(
                          children: [
                            Icon(Icons.image_outlined, color: AppTheme.amber, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Sticker Mixed! ✨',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        )
                      : _composedText.contains('/stickers/')
                          ? const Row(
                              children: [
                                Icon(Icons.auto_fix_high_rounded, color: AppTheme.amber, size: 18),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Custom AI Sticker Generated! ✂️',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppTheme.amber,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              _composedText.isEmpty ? 'Your message appears here…' : _composedText,
                              style: TextStyle(
                                fontFamily: 'NotoSansSinhala',
                                fontSize: 16,
                                color: _composedText.isEmpty
                                    ? AppTheme.onSurfaceLow
                                    : AppTheme.onSurface,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                ),
                if (_composedText.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded,
                        color: AppTheme.amber, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _composedText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard!')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear_rounded,
                        color: AppTheme.onSurfaceLow, size: 20),
                    onPressed: () => setState(() => _composedText = ''),
                  ),
                ],
              ],
            ),
          ),

          // Emoji Row
          EmojiRow(
            onEmojiSelected: (emoji) =>
                setState(() => _composedText += emoji),
          ),

          // Keyboard
          if (_showKeyboard)
            KeyboardView(
              onTextChanged: (text) => setState(() => _composedText = text),
              onDone: () {
                // simulate "send"
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sent: $_composedText'),
                    backgroundColor: AppTheme.success,
                  ),
                );
              },
            ).animate().slideY(begin: 1, end: 0, duration: 300.ms),
        ],
      ),
    );
  }
}
