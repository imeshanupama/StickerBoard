import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../ai/message_rewriter.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class MessageRewriterScreen extends StatefulWidget {
  const MessageRewriterScreen({super.key});

  @override
  State<MessageRewriterScreen> createState() => _MessageRewriterScreenState();
}

class _MessageRewriterScreenState extends State<MessageRewriterScreen> {
  final TextEditingController _inputController = TextEditingController();
  RewriteTone _selectedTone = RewriteTone.casual;
  String? _rewrittenText;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _rewrite() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type a message first.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _rewrittenText = null;
      _errorMessage = null;
    });

    try {
      final result = await MessageRewriterService.rewrite(
        message: input,
        tone: _selectedTone,
        apiKey: kClaudeApiKey,
      );
      setState(() {
        _rewrittenText = result;
        _isLoading = false;
      });
    } on MessageRewriteException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Claude API not configured. Add your API key in main.dart.\n\n'
            'Demo output: "${_getDemoOutput(input, _selectedTone)}"';
        _rewrittenText = _getDemoOutput(input, _selectedTone);
        _isLoading = false;
      });
    }
  }

  String _getDemoOutput(String input, RewriteTone tone) {
    switch (tone) {
      case RewriteTone.formal:
        return 'Dear recipient, I hope this message finds you in good health. $input. Kindly acknowledge receipt at your earliest convenience. Warm regards.';
      case RewriteTone.casual:
        return 'Hey! $input — no biggie, just letting you know 😊';
      case RewriteTone.funny:
        return '$input 😂 ...okay but seriously tho 💀 send help 🚑';
      case RewriteTone.savage:
        return '$input. And no, I will not elaborate further. 🔥';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('AI Message Rewriter'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: AppTheme.amberGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Text('🤖 ', style: TextStyle(fontSize: 12)),
                Text('Claude AI',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A0F00))),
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
            _buildInputCard(),
            const SizedBox(height: 20),
            _buildToneSelector(),
            const SizedBox(height: 20),
            _buildRewriteButton(),
            if (_isLoading) ...[
              const SizedBox(height: 24),
              _buildLoadingState(),
            ],
            if (_rewrittenText != null) ...[
              const SizedBox(height: 24),
              _buildResultCard(),
            ],
            if (_errorMessage != null && _rewrittenText == null) ...[
              const SizedBox(height: 24),
              _buildErrorCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text('✍️ ', style: TextStyle(fontSize: 16)),
                Text(
                  'Your Message',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSurfaceMid),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _inputController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText:
                    'Type your message here…\n\nE.g. "hey can u send the report by tmr"',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
          ],
        ),
      );

  Widget _buildToneSelector() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose Tone',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: RewriteTone.values
                .map((tone) => _ToneChip(
                      tone: tone,
                      isSelected: _selectedTone == tone,
                      onTap: () => setState(() => _selectedTone = tone),
                    ))
                .toList(),
          ),
        ],
      );

  Widget _buildRewriteButton() => Container(
        decoration: _isLoading ? null : AppDecorations.amberGlow(),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _rewrite,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            backgroundColor:
                _isLoading ? AppTheme.surfaceHigh : Colors.transparent,
            shadowColor: Colors.transparent,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppTheme.amber,
                  ),
                )
              : Text(
                  '${_selectedTone.emoji} Rewrite as ${_selectedTone.label}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
        ),
      );

  Widget _buildLoadingState() => Column(
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.amber,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Claude is thinking ${_selectedTone.emoji}…',
            style: const TextStyle(color: AppTheme.onSurfaceMid),
          ),
        ],
      );

  Widget _buildResultCard() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1A00), Color(0xFF1E1500)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.amber.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.amber.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('${_selectedTone.emoji} ', style: const TextStyle(fontSize: 18)),
                Text(
                  '${_selectedTone.label} Version',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.amber,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _rewrittenText!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard! 📋')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.amber.withOpacity(0.4)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.copy_rounded,
                            size: 13, color: AppTheme.amber),
                        SizedBox(width: 4),
                        Text('Copy',
                            style: TextStyle(
                                fontSize: 12, color: AppTheme.amber)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: Color(0xFF2A2000)),
            const SizedBox(height: 14),
            SelectableText(
              _rewrittenText!,
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.onSurface,
                height: 1.65,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _rewrite,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Regenerate'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);

  Widget _buildErrorCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.error.withOpacity(0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppTheme.error, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.onSurfaceMid, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

// ─── Tone Chip ────────────────────────────────────────────────────────────────
class _ToneChip extends StatelessWidget {
  final RewriteTone tone;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToneChip({
    required this.tone,
    required this.isSelected,
    required this.onTap,
  });

  static const Map<RewriteTone, List<Color>> _gradients = {
    RewriteTone.formal:  [Color(0xFF1E2A3B), Color(0xFF0F1928)],
    RewriteTone.casual:  [Color(0xFF1E2A1E), Color(0xFF0F1F0F)],
    RewriteTone.funny:   [Color(0xFF2A2A00), Color(0xFF1A1A00)],
    RewriteTone.savage:  [Color(0xFF2A0F0F), Color(0xFF1A0707)],
  };

  static const Map<RewriteTone, Color> _borderColors = {
    RewriteTone.formal:  Color(0xFF3B82F6),
    RewriteTone.casual:  Color(0xFF10B981),
    RewriteTone.funny:   Color(0xFFF59E0B),
    RewriteTone.savage:  Color(0xFFEF4444),
  };

  @override
  Widget build(BuildContext context) {
    final border = _borderColors[tone]!;
    final gradient = _gradients[tone]!;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? border : border.withOpacity(0.3),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: border.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            Text(tone.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tone.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? border : AppTheme.onSurface,
                    ),
                  ),
                  Text(
                    _subtitle(tone),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9, color: AppTheme.onSurfaceLow),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(RewriteTone tone) {
    switch (tone) {
      case RewriteTone.formal:  return 'Professional & polite';
      case RewriteTone.casual:  return 'Friendly & warm';
      case RewriteTone.funny:   return 'LOL material 😂';
      case RewriteTone.savage:  return 'Bold & no-nonsense 🔥';
    }
  }
}
