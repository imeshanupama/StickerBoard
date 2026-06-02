import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../ai/background_remover.dart';
import '../models/sticker.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class ImageToStickerScreen extends StatefulWidget {
  const ImageToStickerScreen({super.key});

  @override
  State<ImageToStickerScreen> createState() => _ImageToStickerScreenState();
}

class _ImageToStickerScreenState extends State<ImageToStickerScreen> {
  // ─── State ────────────────────────────────────────────────────────────────
  File? _originalImage;
  String? _stickerPath;
  bool _isProcessing = false;
  double _progress = 0;
  String _statusMessage = '';
  StickerCategory _category = StickerCategory.custom;

  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  // ─── Image Picking ────────────────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() {
      _originalImage = File(picked.path);
      _stickerPath = null;
    });
  }

  // ─── Background Removal ───────────────────────────────────────────────────

  Future<void> _removeBackground() async {
    if (_originalImage == null) return;

    setState(() {
      _isProcessing = true;
      _progress = 0.1;
      _statusMessage = 'Uploading image…';
    });

    try {
      setState(() { _progress = 0.3; _statusMessage = 'Removing background…'; });

      final name = _nameController.text.trim().isEmpty
          ? 'sticker_${DateTime.now().millisecondsSinceEpoch}'
          : _nameController.text.trim().replaceAll(' ', '_');

      final stickerPath = await BackgroundRemover.removeAndSave(
        imageFile: _originalImage!,
        fileName: name,
        apiKey: kRemoveBgApiKey,
      );

      setState(() { _progress = 0.7; _statusMessage = 'Saving sticker…'; });

      // Save locally
      final sticker = Sticker(
        name: name,
        localPath: stickerPath,
        category: _category,
        tags: [_category.name, 'custom'],
      );

      // Upload to Supabase
      try {
        final url = await SupabaseService.uploadSticker(
          file: File(stickerPath),
          stickerId: sticker.id,
        );
        sticker.copyWith(remoteUrl: url);
        await SupabaseService.saveSticker(sticker.toJson());
      } catch (e) {
        debugPrint('Supabase upload failed (non-fatal): $e');
      }

      setState(() {
        _stickerPath = stickerPath;
        _progress = 1.0;
        _statusMessage = 'Sticker ready! ✨';
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = '';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Image to Sticker'),
        actions: [
          if (_stickerPath != null)
            TextButton.icon(
              onPressed: _saveAndClose,
              icon: const Icon(Icons.check_rounded, color: AppTheme.success),
              label: const Text('Save', style: TextStyle(color: AppTheme.success)),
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
            _buildSourceButtons(),
            if (_originalImage != null) ...[
              const SizedBox(height: 24),
              _buildNameField(),
              const SizedBox(height: 16),
              _buildCategorySelector(),
              const SizedBox(height: 20),
              _buildPreviewArea(),
              const SizedBox(height: 20),
              if (!_isProcessing && _stickerPath == null)
                _buildProcessButton(),
              if (_isProcessing)
                _buildProgressIndicator(),
              if (_stickerPath != null)
                _buildResultActions(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.card(),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: AppDecorations.amberGlow(),
              child: const Center(child: Text('✂️', style: TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Background Removal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Powered by Remove.bg — converts any photo into a transparent PNG sticker',
                    style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceMid),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildSourceButtons() => Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Gallery'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Camera'),
            ),
          ),
        ],
      );

  Widget _buildNameField() => TextField(
        controller: _nameController,
        decoration: const InputDecoration(
          labelText: 'Sticker name',
          hintText: 'e.g. My Avatar',
          prefixIcon: Icon(Icons.label_outline_rounded),
        ),
      );

  Widget _buildCategorySelector() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceMid),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: StickerCategory.values
                  .where((c) =>
                      c != StickerCategory.recent)
                  .map(
                    (cat) => GestureDetector(
                      onTap: () => setState(() => _category = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _category == cat
                              ? AppTheme.amber.withValues(alpha: 0.2)
                              : AppTheme.surfaceHigh,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _category == cat
                                ? AppTheme.amber
                                : AppTheme.surfaceBorder,
                          ),
                        ),
                        child: Text(
                          '${cat.emoji} ${cat.displayName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: _category == cat
                                ? AppTheme.amber
                                : AppTheme.onSurfaceMid,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );

  Widget _buildPreviewArea() => Row(
        children: [
          // Original
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Original',
                  style: TextStyle(
                      fontSize: 12, color: AppTheme.onSurfaceMid),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _originalImage!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Result
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Sticker',
                  style: TextStyle(
                      fontSize: 12, color: AppTheme.onSurfaceMid),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceBorder),
                  ),
                  child: _stickerPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.file(
                            File(_stickerPath!),
                            fit: BoxFit.contain,
                          ),
                        )
                      : const Center(
                          child: Icon(Icons.auto_fix_high_rounded,
                              color: AppTheme.amber, size: 40),
                        ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildProcessButton() => Container(
        decoration: AppDecorations.amberGlow(),
        child: ElevatedButton.icon(
          onPressed: _removeBackground,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
          ),
          icon: const Text('✂️', style: TextStyle(fontSize: 20)),
          label: const Text(
            'Remove Background',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      );

  Widget _buildProgressIndicator() => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 6,
              backgroundColor: AppTheme.surfaceHigh,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.amber),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _statusMessage,
            style: const TextStyle(
                fontSize: 13, color: AppTheme.onSurfaceMid),
          ),
        ],
      );

  Widget _buildResultActions() => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 20),
                SizedBox(width: 8),
                Text('Sticker created successfully!',
                    style: TextStyle(color: AppTheme.success, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _originalImage = null;
                      _stickerPath = null;
                    });
                  },
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('New Sticker'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saveAndClose,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save & Close'),
                ),
              ),
            ],
          ),
        ],
      );

  void _saveAndClose() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sticker saved to your library! 🎉'),
        backgroundColor: AppTheme.success,
      ),
    );
    Navigator.of(context).pop();
  }
}
