import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_theme.dart';
import '../sinhala/word_predictor.dart';
import '../ai/background_remover.dart';
import '../services/emoji_kitchen_service.dart';
import '../models/sticker.dart';
import '../services/supabase_service.dart';
import '../main.dart';

enum KeyboardMode { english, sinhala }

/// Bottom-sheet style custom keyboard panel.
/// Includes:
///   - Sinhala/English toggle
///   - Live transliteration bar with word predictions
///   - Full QWERTY key layout
///   - Emoji shortcut row
class KeyboardView extends StatefulWidget {
  final ValueChanged<String> onTextChanged;
  final VoidCallback? onDone;

  const KeyboardView({
    super.key,
    required this.onTextChanged,
    this.onDone,
  });

  @override
  State<KeyboardView> createState() => _KeyboardViewState();
}

class _KeyboardViewState extends State<KeyboardView>
    with TickerProviderStateMixin {
  // ─── State ────────────────────────────────────────────────────────────────
  KeyboardMode _mode = KeyboardMode.sinhala;
  String _inputBuffer = '';
  String _outputText  = '';
  List<PredictionEntry> _predictions = [];
  bool _capsLock = false;
  bool _showNumbersAndSymbols = false;
  bool _showAltSymbols = false;
  bool _showStickers = false;
  int _stickerPanelTab = 0; // 0: Emojis, 1: Stickers, 2: Mix, 3: Create

  // Emoji Kitchen Mixer State
  String? _mixEmoji1;
  String? _mixEmoji2;
  String? _mixUrl;
  bool _mixLoading = false;

  // AI Background Removal Creator State
  bool _createProcessing = false;
  String? _createdStickerPath;
  String _createStatusMessage = '';
  List<String> _localStickers = [];

  late final AnimationController _modeAnim;

  // ─── QWERTY Layout ────────────────────────────────────────────────────────
  static const List<List<String>> _qwerty = [
    ['q','w','e','r','t','y','u','i','o','p'],
    ['a','s','d','f','g','h','j','k','l'],
    ['⇧','z','x','c','v','b','n','m','⌫'],
    ['123','😊','space','return'],
  ];

  static const List<List<String>> _numbers = [
    ['1','2','3','4','5','6','7','8','9','0'],
    ['-','/',':',';','(',')','\$','&','@','"'],
    ['#+=','!',',','?','.',"'",'⌫'],
    ['ABC','😊','space','return'],
  ];

  static const List<List<String>> _symbols = [
    ['[',']','{','}','#','%','^','*','+','='],
    ['_','\\','|','~','<','>','€','£','¥','•'],
    ['123','!','/','?','.',"'",'⌫'],
    ['ABC','😊','space','return'],
  ];

  @override
  void initState() {
    super.initState();
    _modeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _loadLocalStickers();
  }

  Future<void> _loadLocalStickers() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final stickersDir = Directory('${docsDir.path}/stickers');
      if (await stickersDir.exists()) {
        final files = stickersDir.listSync();
        final paths = files
            .where((f) => f is File && f.path.endsWith('.png'))
            .map((f) => f.path)
            .toList();
        setState(() {
          _localStickers = paths;
        });
      }
    } catch (e) {
      debugPrint('Error loading local stickers: $e');
    }
  }

  @override
  void dispose() {
    _modeAnim.dispose();
    super.dispose();
  }

  // ─── Logic ────────────────────────────────────────────────────────────────

  void _onKeyTap(String key) {
    switch (key) {
      case '⌫':
        if (_inputBuffer.isNotEmpty) {
          _inputBuffer = _inputBuffer.substring(0, _inputBuffer.length - 1);
        } else if (_outputText.isNotEmpty) {
          _outputText = _outputText.substring(0, _outputText.length - 1);
        }
        break;
      case '⇧':
        setState(() => _capsLock = !_capsLock);
        return;
      case 'space':
        if (_mode == KeyboardMode.sinhala && _inputBuffer.isNotEmpty) {
          _commitBuffer();
        }
        _outputText += ' ';
        break;
      case 'return':
        _commitBuffer();
        _outputText += '\n';
        break;
      case '123':
        setState(() {
          _showStickers = false;
          if (_showNumbersAndSymbols && _showAltSymbols) {
            _showAltSymbols = false;
          } else {
            _showNumbersAndSymbols = true;
            _showAltSymbols = false;
          }
        });
        return;
      case 'ABC':
        setState(() {
          _showStickers = false;
          _showNumbersAndSymbols = false;
          _showAltSymbols = false;
        });
        return;
      case '#+=':
        setState(() {
          _showStickers = false;
          _showAltSymbols = true;
        });
        return;
      case '😊':
        setState(() {
          _commitBuffer();
          _showStickers = !_showStickers;
          _stickerPanelTab = 0; // default to Emojis
        });
        return;
      default:
        final char = _capsLock ? key.toUpperCase() : key;
        if (_mode == KeyboardMode.sinhala) {
          final isLetter = RegExp(r'^[a-zA-Z]$').hasMatch(char);
          if (isLetter) {
            _inputBuffer += char;
            _predictions = SinhalaEngine.predict(_inputBuffer);
          } else {
            _commitBuffer();
            _outputText += char;
          }
        } else {
          _outputText += char;
        }
    }

    if (_mode == KeyboardMode.sinhala) {
      final live = SinhalaEngine.liveTransliterate(_inputBuffer);
      widget.onTextChanged(_outputText + live);
    } else {
      widget.onTextChanged(_outputText);
    }

    setState(() {});
  }

  void _commitBuffer() {
    if (_inputBuffer.isEmpty) return;
    _outputText += SinhalaEngine.transliterate(_inputBuffer);
    _inputBuffer = '';
    _predictions = [];
    widget.onTextChanged(_outputText);
    setState(() {});
  }

  void _onPredictionTap(PredictionEntry entry) {
    _outputText += entry.sinhala;
    _inputBuffer = '';
    _predictions = [];
    widget.onTextChanged(_outputText);
    setState(() {});
  }

  void _toggleMode() {
    _commitBuffer();
    setState(() {
      _mode = _mode == KeyboardMode.sinhala
          ? KeyboardMode.english
          : KeyboardMode.sinhala;
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF181818),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          _buildModeBar(),
          if (_showStickers)
            _buildStickerPanel()
          else ...[
            if (_predictions.isNotEmpty) _buildPredictionBar(),
            if (_mode == KeyboardMode.sinhala && _inputBuffer.isNotEmpty)
              _buildLivePreview(),
            _buildKeyRows(),
          ],
          SizedBox(height: MediaQuery.of(context).padding.bottom + 4),
        ],
      ),
    );
  }

  Widget _buildStickerPanel() {
    switch (_stickerPanelTab) {
      case 0:
        return _buildEmojisTab();
      case 1:
        return _buildStickersTab();
      case 2:
        return _buildMixTab();
      case 3:
        return _buildCreateTab();
      default:
        return _buildEmojisTab();
    }
  }

  Widget _buildTabHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _showStickers = false),
              icon: const Icon(Icons.keyboard_rounded, color: AppTheme.amber, size: 16),
              label: const Text('ABC', style: TextStyle(color: AppTheme.amber, fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            const SizedBox(width: 4),
            _buildCategoryTab(0, '😊', 'Emojis'),
            _buildCategoryTab(1, '🖼️', 'Stickers'),
            _buildCategoryTab(2, '🔀', 'Mix'),
            _buildCategoryTab(3, '✂️', 'Create'),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(int tabIndex, String emoji, String label) {
    final isSelected = _stickerPanelTab == tabIndex;
    return GestureDetector(
      onTap: () => setState(() => _stickerPanelTab = tabIndex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.amber.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.amber.withOpacity(0.4) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$emoji ', style: const TextStyle(fontSize: 11)),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojisTab() {
    final List<String> emojis = [
      '😀','😂','😍','🥰','😎','🤔','😭','😤','🎉','❤️','🔥','✨',
      '🌸','🌙','⭐','🇱🇰','🐘','🦚','🍛','🥥','🌴','🏏','⚽','💯',
      '👍','👏','🙌','🙏','🥳','🥹','🤩','💡','🤖','🎨','✍️','🍿',
    ];

    return Container(
      height: 194, // Matches standard keyboard rows height perfectly!
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _buildTabHeader(),
          const Divider(height: 1, color: AppTheme.surfaceBorder),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: emojis.length,
              itemBuilder: (context, index) {
                final emoji = emojis[index];
                return GestureDetector(
                  onTap: () {
                    _outputText += emoji;
                    widget.onTextChanged(_outputText);
                    setState(() {});
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.surfaceBorder),
                    ),
                    alignment: Alignment.center,
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickersTab() {
    final List<String> defaultStickers = [
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f600/u1f600_u1f600.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f602/u1f602_u1f602.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f60d/u1f60d_u1f60d.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f60e/u1f60e_u1f60e.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f62d/u1f62d_u1f62d.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u2764/u2764_u1f600.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f480/u1f480_u1f480.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f4af/u1f4af_u1f4af.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f349/u1f349_u1f349.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f382/u1f382_u1f382.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f3cf/u1f3cf_u1f3cf.png',
      'https://www.gstatic.com/android/keyboard/emojikitchen/20201001/u1f338/u1f338_u1f338.png',
    ];

    final List<String> allStickers = [..._localStickers, ...defaultStickers];

    return Container(
      height: 194, // Matches standard keyboard rows height perfectly!
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _buildTabHeader(),
          const Divider(height: 1, color: AppTheme.surfaceBorder),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: allStickers.length,
              itemBuilder: (context, index) {
                final item = allStickers[index];
                final isLocal = !item.startsWith('http');

                return GestureDetector(
                  onTap: () async {
                    _outputText = item;
                    widget.onTextChanged(_outputText);
                    setState(() {});

                    await Clipboard.setData(ClipboardData(text: item));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isLocal
                              ? 'Custom sticker loaded to chat! 🖼️📋'
                              : 'Sticker URL copied to clipboard! 📋'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.surfaceBorder),
                    ),
                    alignment: Alignment.center,
                    child: isLocal
                        ? Image.file(
                            File(item),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, size: 20, color: AppTheme.onSurfaceLow),
                          )
                        : Image.network(
                            item,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, size: 20, color: AppTheme.onSurfaceLow),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMixTab() {
    final List<String> mixerEmojis = [
      '😀','😂','😍','🥰','😎','🤔','😭','😤','🎉','❤️','🔥','✨',
      '🌸','🌙','⭐','💯','🙏','😴','👋','🤝','😹','🎭','🍛','🍕',
    ];

    return Container(
      height: 194, // Height matches standard keyboard rows height perfectly!
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _buildTabHeader(),
          const Divider(height: 1, color: AppTheme.surfaceBorder),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF1F1F1F),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMixSlot(_mixEmoji1, 'First'),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('+', style: TextStyle(fontSize: 18, color: Colors.white54)),
                ),
                _buildMixSlot(_mixEmoji2, 'Second'),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('=', style: TextStyle(fontSize: 18, color: Colors.white54)),
                ),
                _mixLoading
                    ? const SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.amber),
                      )
                    : _buildMixResultSlot(),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.0,
              ),
              itemCount: mixerEmojis.length,
              itemBuilder: (context, index) {
                final emoji = mixerEmojis[index];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_mixEmoji1 == null) {
                        _mixEmoji1 = emoji;
                      } else if (_mixEmoji2 == null) {
                        _mixEmoji2 = emoji;
                        _runMixer();
                      } else {
                        _mixEmoji1 = emoji;
                        _mixEmoji2 = null;
                        _mixUrl = null;
                      }
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _runMixer() {
    if (_mixEmoji1 == null || _mixEmoji2 == null) return;
    setState(() => _mixLoading = true);
    final url = EmojiKitchenService.getCombinedUrl(_mixEmoji1!, _mixEmoji2!);
    setState(() {
      _mixUrl = url;
      _mixLoading = false;
    });
    if (url != null) {
      _outputText = url;
      widget.onTextChanged(_outputText);
    }
  }

  Widget _buildMixSlot(String? emoji, String label) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: emoji != null
          ? Text(emoji, style: const TextStyle(fontSize: 18))
          : const Icon(Icons.add, color: Colors.white24, size: 16),
    );
  }

  Widget _buildMixResultSlot() {
    return GestureDetector(
      onTap: () async {
        if (_mixUrl != null) {
          await Clipboard.setData(ClipboardData(text: _mixUrl!));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Mixed sticker copied! 📋'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        }
      },
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.amber.withOpacity(0.5)),
        ),
        alignment: Alignment.center,
        child: _mixUrl != null
            ? Image.network(_mixUrl!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, size: 16))
            : const Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
      ),
    );
  }

  Widget _buildCreateTab() {
    return Container(
      height: 194, // Height matches standard keyboard rows height perfectly!
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _buildTabHeader(),
          const Divider(height: 1, color: AppTheme.surfaceBorder),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: _createProcessing
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: AppTheme.amber, strokeWidth: 2),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _createStatusMessage,
                          style: const TextStyle(fontSize: 11, color: AppTheme.onSurfaceMid),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: Text(
                            '✂️ Create Custom Sticker',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.amber),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Center(
                          child: Text(
                            'AI background removal instantly inside the keyboard!',
                            style: TextStyle(fontSize: 10, color: AppTheme.onSurfaceLow),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _pickAndCreate(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_outlined, size: 14),
                                label: const Text('Gallery', style: TextStyle(fontSize: 11)),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickAndCreate(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_outlined, size: 14),
                                label: const Text('Camera', style: TextStyle(fontSize: 11)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  side: const BorderSide(color: AppTheme.surfaceBorder),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_createdStickerPath != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.success.withOpacity(0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 12),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Saved & copied! Paste to share!',
                                    style: const TextStyle(color: AppTheme.success, fontSize: 10, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndCreate(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() {
      _createProcessing = true;
      _createdStickerPath = null;
      _createStatusMessage = 'Uploading image…';
    });

    try {
      setState(() => _createStatusMessage = 'Removing background…');
      final originalFile = File(picked.path);
      final name = 'sticker_${DateTime.now().millisecondsSinceEpoch}';

      final stickerPath = await BackgroundRemover.removeAndSave(
        imageFile: originalFile,
        fileName: name,
        apiKey: kRemoveBgApiKey,
      );

      setState(() => _createStatusMessage = 'Saving to library…');

      final sticker = Sticker(
        name: name,
        localPath: stickerPath,
        category: StickerCategory.custom,
        tags: ['custom', 'keyboard'],
      );

      try {
        final url = await SupabaseService.uploadSticker(
          file: File(stickerPath),
          stickerId: sticker.id,
        );
        sticker.copyWith(remoteUrl: url);
        await SupabaseService.saveSticker(sticker.toJson());
      } catch (e) {
        debugPrint('Supabase upload failed: $e');
      }

      await Clipboard.setData(ClipboardData(text: stickerPath));

      await _loadLocalStickers();

      setState(() {
        _createProcessing = false;
        _createdStickerPath = stickerPath;
        _outputText = stickerPath;
        widget.onTextChanged(_outputText);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sticker generated & path copied to clipboard! 📋🎉'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _createProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Widget _buildDragHandle() => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppTheme.surfaceBorder,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _buildModeBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            // Mode toggle
            GestureDetector(
              onTap: _toggleMode,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: _mode == KeyboardMode.sinhala
                      ? AppTheme.amber
                      : AppTheme.surfaceHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _mode == KeyboardMode.sinhala ? 'සිං' : 'EN',
                      style: TextStyle(
                        fontFamily: _mode == KeyboardMode.sinhala
                            ? 'NotoSansSinhala'
                            : null,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _mode == KeyboardMode.sinhala
                            ? const Color(0xFF1A0F00)
                            : AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 14,
                      color: _mode == KeyboardMode.sinhala
                          ? const Color(0xFF1A0F00)
                          : AppTheme.onSurfaceMid,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Mode label
            Text(
              _mode == KeyboardMode.sinhala
                  ? 'ෆොනෙටික් ටයිප් (Phonetic)'
                  : 'English Keyboard',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.onSurfaceLow,
              ),
            ),
          ],
        ),
      );

  Widget _buildLivePreview() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.amber.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.amber.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(
              'EN: ',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.amber.withOpacity(0.7),
              ),
            ),
            Text(
              _inputBuffer,
              style: const TextStyle(fontSize: 13, color: AppTheme.onSurfaceMid),
            ),
            const SizedBox(width: 8),
            const Text('→', style: TextStyle(color: AppTheme.amber)),
            const SizedBox(width: 8),
            Text(
              SinhalaEngine.liveTransliterate(_inputBuffer),
              style: const TextStyle(
                fontFamily: 'NotoSansSinhala',
                fontSize: 16,
                color: AppTheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );

  Widget _buildPredictionBar() => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          itemCount: _predictions.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final pred = _predictions[i];
            return GestureDetector(
              onTap: () => _onPredictionTap(pred),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.surfaceBorder),
                ),
                child: Text(
                  pred.sinhala,
                  style: const TextStyle(
                    fontFamily: 'NotoSansSinhala',
                    fontSize: 15,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 150.ms).scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.0, 1.0),
                  duration: 150.ms,
                );
          },
        ),
      );

  List<List<String>> get _currentLayout {
    if (_showNumbersAndSymbols) {
      return _showAltSymbols ? _symbols : _numbers;
    }
    return _qwerty;
  }

  Widget _buildKeyRows() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          children: _currentLayout.map((row) => _buildKeyRow(row)).toList(),
        ),
      );

  Widget _buildKeyRow(List<String> keys) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: keys.map((k) => _buildKey(k)).toList(),
        ),
      );

  Widget _buildKey(String key) {
    final isSpecial = ['⇧', '⌫', '123', 'space', 'return', 'ABC', '#+=', '😊'].contains(key);
    final isAmber = key == 'return';

    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = screenWidth - 8; // Row padding is 4px on each side

    // Calculate regular key width dynamically to fit 10 keys per row perfectly
    // 10 keys with 5px margins total = 50px margins total
    final double regularWidth = ((availableWidth - 50) / 10).clamp(28.0, 46.0);

    double width;
    switch (key) {
      case 'space':
        width = regularWidth * 4.2;
        break;
      case 'return':
        width = regularWidth * 2.1;
        break;
      case '123':
      case 'ABC':
        width = regularWidth * 1.6;
        break;
      case '⇧':
      case '⌫':
      case '#+=':
      case '😊':
        width = regularWidth * 1.3;
        break;
      default:
        width = regularWidth;
    }

    String displayLabel;
    if (key == 'space') {
      displayLabel = _mode == KeyboardMode.sinhala ? 'අ |' : 'space';
    } else if (key == '⇧') {
      displayLabel = _capsLock ? '⇪' : '⇧';
    } else if (_capsLock && key.length == 1) {
      displayLabel = key.toUpperCase();
    } else {
      displayLabel = key;
    }

    return GestureDetector(
      onTap: () => _onKeyTap(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: width,
        height: 42,
        margin: const EdgeInsets.symmetric(horizontal: 2.5),
        decoration: BoxDecoration(
          color: isAmber
              ? AppTheme.amber
              : isSpecial
                  ? AppTheme.surfaceHigh
                  : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              offset: const Offset(0, 2),
              blurRadius: 2,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          displayLabel,
          style: TextStyle(
            fontSize: key == 'space' ? 11 : 15,
            fontWeight: FontWeight.w500,
            color: isAmber ? const Color(0xFF1A0F00) : AppTheme.onSurface,
          ),
        ),
      ),
    );
  }
}
