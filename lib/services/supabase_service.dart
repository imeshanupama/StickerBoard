import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase service for sticker storage and user data.
class SupabaseService {
  SupabaseService._();

  static SupabaseClient get _client => Supabase.instance.client;

  static const String _stickersBucket = 'stickers';
  static const String _stickersTable  = 'sticker_library';

  // ─── Auth ────────────────────────────────────────────────────────────────

  static String? get currentUserId => _client.auth.currentUser?.id;

  static bool get isSignedIn => _client.auth.currentUser != null;

  static Future<void> signInAnonymously() async {
    if (!isSignedIn) {
      await _client.auth.signInAnonymously();
    }
  }

  // ─── Sticker Upload ──────────────────────────────────────────────────────

  /// Uploads a sticker PNG file to Supabase Storage.
  /// Returns the public URL of the uploaded file.
  static Future<String> uploadSticker({
    required File file,
    required String stickerId,
  }) async {
    await signInAnonymously();
    final userId = currentUserId ?? 'anon';
    final path = '$userId/$stickerId.png';

    await _client.storage.from(_stickersBucket).upload(
          path,
          file,
          fileOptions: const FileOptions(
            contentType: 'image/png',
            upsert: true,
          ),
        );

    return _client.storage.from(_stickersBucket).getPublicUrl(path);
  }

  /// Uploads sticker bytes (from Remove.bg) directly.
  static Future<String> uploadStickerBytes({
    required Uint8List bytes,
    required String stickerId,
  }) async {
    await signInAnonymously();
    final userId = currentUserId ?? 'anon';
    final path = '$userId/$stickerId.png';

    await _client.storage.from(_stickersBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/png',
            upsert: true,
          ),
        );

    return _client.storage.from(_stickersBucket).getPublicUrl(path);
  }

  // ─── Sticker Library ─────────────────────────────────────────────────────

  /// Saves sticker metadata to the sticker_library table.
  static Future<void> saveSticker(Map<String, dynamic> stickerJson) async {
    await signInAnonymously();
    await _client.from(_stickersTable).upsert({
      ...stickerJson,
      'user_id': currentUserId,
    });
  }

  /// Fetches all stickers for the current user.
  static Future<List<Map<String, dynamic>>> fetchStickers() async {
    await signInAnonymously();
    final response = await _client
        .from(_stickersTable)
        .select()
        .eq('user_id', currentUserId ?? '')
        .order('created_at', ascending: false);

    return (response as List<dynamic>).cast<Map<String, dynamic>>();
  }

  /// Deletes a sticker by ID (both storage and table row).
  static Future<void> deleteSticker(String stickerId) async {
    await signInAnonymously();
    final userId = currentUserId ?? 'anon';

    await _client.storage
        .from(_stickersBucket)
        .remove(['$userId/$stickerId.png']);

    await _client.from(_stickersTable).delete().eq('id', stickerId);
  }

  /// Updates lastUsedAt for a sticker.
  static Future<void> markStickerUsed(String stickerId) async {
    await signInAnonymously();
    await _client.from(_stickersTable).update({
      'last_used_at': DateTime.now().toIso8601String(),
      'use_count': _client.rpc('increment_use_count', params: {'sticker_id': stickerId}),
    }).eq('id', stickerId);
  }
}
