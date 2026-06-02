import 'package:dio/dio.dart';

/// Rewriting tone options.
enum RewriteTone {
  formal,
  casual,
  funny,
  savage,
}

extension RewriteToneExt on RewriteTone {
  String get label {
    switch (this) {
      case RewriteTone.formal:  return 'Formal';
      case RewriteTone.casual:  return 'Casual';
      case RewriteTone.funny:   return 'Funny';
      case RewriteTone.savage:  return 'Savage';
    }
  }

  String get emoji {
    switch (this) {
      case RewriteTone.formal:  return '👔';
      case RewriteTone.casual:  return '😊';
      case RewriteTone.funny:   return '😂';
      case RewriteTone.savage:  return '🔥';
    }
  }

  String get systemPrompt {
    switch (this) {
      case RewriteTone.formal:
        return '''You are a professional message rewriter for Sri Lankan users.
Rewrite the given message in a polite, formal, and respectful tone.
Keep it concise and professional. Output only the rewritten message, no explanation.''';
      case RewriteTone.casual:
        return '''You are a friendly message rewriter for Sri Lankan users.
Rewrite the given message in a casual, warm, and friendly tone, like texting a close friend.
You may mix in light Sri Lankan slang if appropriate. Output only the rewritten message.''';
      case RewriteTone.funny:
        return '''You are a comedy writer rewriting messages for Sri Lankan users.
Make the message hilariously funny while keeping the core meaning.
Add humor, wordplay, or relatable Sri Lankan references if appropriate.
Output only the rewritten message.''';
      case RewriteTone.savage:
        return '''You are a bold, no-nonsense message rewriter for Sri Lankan users.
Rewrite the given message with a savage, edgy, and brutally honest tone.
Be direct, confident, and slightly sarcastic. Keep it safe but sharp.
Output only the rewritten message.''';
    }
  }
}

/// Service for rewriting messages using Claude (Anthropic) API.
class MessageRewriterService {
  MessageRewriterService._();

  static const String _apiEndpoint = 'https://api.anthropic.com/v1/messages';
  static const String _apiKey      = 'YOUR_CLAUDE_API_KEY';
  static const String _model       = 'claude-3-5-sonnet-latest';

  static final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 40),
  ));

  /// Rewrites [message] in the given [tone] using Claude.
  static Future<String> rewrite({
    required String message,
    required RewriteTone tone,
    String apiKey = _apiKey,
  }) async {
    if (message.trim().isEmpty) {
      throw const MessageRewriteException('Message cannot be empty.');
    }

    final response = await _dio.post<Map<String, dynamic>>(
      _apiEndpoint,
      data: {
        'model': _model,
        'max_tokens': 1024,
        'system': tone.systemPrompt,
        'messages': [
          {'role': 'user', 'content': message.trim()},
        ],
      },
      options: Options(
        headers: {
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
      ),
    );

    final data = response.data;
    if (data == null) throw const MessageRewriteException('Empty response from Claude.');

    final content = data['content'] as List<dynamic>?;
    if (content == null || content.isEmpty) {
      throw const MessageRewriteException('No content in Claude response.');
    }

    final text = content.first['text'] as String?;
    if (text == null || text.isEmpty) {
      throw const MessageRewriteException('Empty text in Claude response.');
    }

    return text.trim();
  }

  /// Returns all four tone variants simultaneously.
  static Future<Map<RewriteTone, String>> rewriteAll({
    required String message,
    String apiKey = _apiKey,
  }) async {
    final futures = RewriteTone.values.map(
      (tone) => rewrite(message: message, tone: tone, apiKey: apiKey)
          .then((result) => MapEntry(tone, result)),
    );
    final entries = await Future.wait(futures);
    return Map.fromEntries(entries);
  }
}

class MessageRewriteException implements Exception {
  final String message;
  const MessageRewriteException(this.message);

  @override
  String toString() => 'MessageRewriteException: $message';
}
