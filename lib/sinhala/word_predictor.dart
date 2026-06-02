import 'phonetic_map.dart';

/// Helakuru-style Sinhala transliteration engine.
///
/// Rules:
///   • Input is CASE-SENSITIVE — uppercase gives long/retroflex variants.
///   • Dictionary exact-match first (case-insensitive).
///   • Then greedy-longest-match tokenization.
///   • Syllable building:
///       V          → standalone vowel letter
///       C + V      → consonant + vowel diacritic
///       C + C      → first consonant + ් (hal kirima) + second consonant
///       C at end   → consonant + ් (hal kirima)  ← BUG was here before
///
/// Quick reference for users:
///   a/A  i/I  u/U  e/E  o/O  →  short/long vowels
///   aa ii uu ee oo           →  also long vowels
///   t/T  d/D  n/N  l/L  s/S →  dental / retroflex
///   sh → ශ   ch → ච   th → ථ   Th → ඨ
///   ksh → ක්ෂ
class SinhalaEngine {
  // ─── Public API ───────────────────────────────────────────────────────────

  /// Transliterates [input] to Sinhala Unicode.
  /// Dictionary words take priority over phonetic generation.
  static String transliterate(String input) {
    if (input.trim().isEmpty) return '';
    final trimmed = input.trim();

    // 1. Case-insensitive dictionary lookup
    final lower = trimmed.toLowerCase();
    if (SinhalaWordDictionary.words.containsKey(lower)) {
      return SinhalaWordDictionary.words[lower]!;
    }

    // 2. Tokenize (case-sensitive — do NOT lowercase)
    final tokens = _tokenize(trimmed);

    // 3. Build Sinhala output
    return _buildOutput(tokens);
  }

  /// Same as [transliterate] — used for live preview while typing.
  static String liveTransliterate(String input) => transliterate(input);

  // ─── Word Prediction ──────────────────────────────────────────────────────

  /// Returns up to [limit] dictionary predictions matching [prefix].
  static List<PredictionEntry> predict(String prefix, {int limit = 5}) {
    return SinhalaWordDictionary.getSuggestions(prefix, limit: limit)
        .map((e) => PredictionEntry(phonetic: e.key, sinhala: e.value))
        .toList();
  }

  // ─── Tokenizer ────────────────────────────────────────────────────────────

  /// Splits [input] into a flat list of phoneme strings.
  /// Tries consonants first (longest match), then vowels, then passthrough.
  static List<String> _tokenize(String input) {
    final tokens = <String>[];
    int i = 0;

    while (i < input.length) {
      // ── Try vowels first at word start / after a vowel token ──────────────
      // (We always try vowels before consonants so that 'a', 'e', 'o'… are
      //  not swallowed by a consonant match that happens to start with that char.
      //  Actually consonants don't start with vowel letters, so order here only
      //  matters for multi-char vowels like 'aa', 'ee' which must beat 'a', 'e'.)

      bool matched = false;

      // ── Try consonant clusters (longest-first) ───────────────────────────
      for (final key in PhoneticMap.consonantKeys) {
        if (input.startsWith(key, i)) {
          // Edge-case: don't let 'sh' consume a capital 'S' followed by 'h'
          // because 'Sh' is not 'sh'. The startsWith is case-sensitive, so
          // 'Sh'.startsWith('sh') == false → naturally handled ✓
          tokens.add(key);
          i += key.length;
          matched = true;
          break;
        }
      }

      if (!matched) {
        // ── Try vowels (longest-first) ───────────────────────────────────
        for (final key in PhoneticMap.vowelKeys) {
          if (input.startsWith(key, i)) {
            tokens.add(key);
            i += key.length;
            matched = true;
            break;
          }
        }
      }

      if (!matched) {
        // Unknown character — pass through as-is (space, digit, punctuation)
        tokens.add(input[i]);
        i++;
      }
    }

    return tokens;
  }

  // ─── Output Builder ───────────────────────────────────────────────────────

  /// Converts a token list to Sinhala Unicode string.
  static String _buildOutput(List<String> tokens) {
    final buf = StringBuffer();
    int i = 0;
    // Track whether the previous output was a consonant waiting for a vowel.
    // (We use positional look-ahead instead of state flags for clarity.)

    while (i < tokens.length) {
      final token = tokens[i];

      if (PhoneticMap.isConsonantKey(token)) {
        final consonantChar = PhoneticMap.consonantTable[token]!;

        // Look ahead: is the very next token a vowel?
        final nextToken = (i + 1 < tokens.length) ? tokens[i + 1] : null;

        if (nextToken != null && PhoneticMap.isVowelKey(nextToken)) {
          // ── CV syllable ──────────────────────────────────────────────────
          final diacritic = PhoneticMap.vowelTable[nextToken]![1];
          buf.write(consonantChar);
          buf.write(diacritic); // empty string for 'a' (inherent vowel)
          i += 2; // consumed consonant + vowel
        } else {
          // ── Consonant with no following vowel → hal kirima ───────────────
          // This covers BOTH mid-word clusters (CC) AND terminal consonants.
          // Previous code only added ් for mid-word; terminal was skipped → BUG FIXED.
          buf.write(consonantChar);
          buf.write('්'); // hal kirima (virama) — always
          i++;
        }
      } else if (PhoneticMap.isVowelKey(token)) {
        // ── Standalone vowel ─────────────────────────────────────────────
        buf.write(PhoneticMap.vowelTable[token]![0]);
        i++;
      } else {
        // ── Passthrough (space, number, punctuation) ──────────────────────
        buf.write(token);
        i++;
      }
    }

    return buf.toString();
  }
}

/// A single word-prediction result.
class PredictionEntry {
  final String phonetic;
  final String sinhala;
  const PredictionEntry({required this.phonetic, required this.sinhala});
}
