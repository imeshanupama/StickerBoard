/// Helakuru-style phoneme tables for Sinhala transliteration.
///
/// CASE MATTERS:
///   Uppercase vowels   → long forms:  A=ආ  I=ඊ  U=ඌ  E=ඒ  O=ඕ
///   Lowercase vowels   → short forms: a=අ  i=ඉ  u=උ  e=එ  o=ඔ
///   Double vowels      → long forms:  aa=ආ ii=ඊ uu=ඌ ee=ඒ oo=ඕ
///
///   Uppercase consonants → retroflex:  T=ට  D=ඩ  N=ණ  L=ළ  S=ෂ
///   Lowercase consonants → dental:     t=ත  d=ද  n=න  l=ල  s=ස
///   Digraphs:  sh=ශ  ch=ච  th=ථ  Th=ඨ  dh=ධ  ph=ඵ  bh=භ  ksh=ක්ෂ
library;

class PhoneticMap {
  PhoneticMap._();

  // ─── Consonant Table ──────────────────────────────────────────────────────
  /// Maps phoneme string → Sinhala consonant character.
  /// Order: longest-first for greedy tokenization.
  static const Map<String, String> consonantTable = {
    // ── 3-char clusters ──
    'ksh': 'ක්ෂ',
    'ndr': 'ඳ',

    // ── 2-char clusters (check before single chars) ──
    'sh': 'ශ',   // palatal  ශ  (most common 'sh' sound)
    'ch': 'ච',
    'gh': 'ඝ',
    'kh': 'ඛ',
    'ph': 'ඵ',
    'bh': 'භ',
    'dh': 'ධ',
    'th': 'ථ',   // dental aspirate
    'Th': 'ඨ',   // retroflex aspirate
    'Dh': 'ඪ',   // retroflex aspirate
    'nh': 'ඤ',
    'jh': 'ඣ',
    'ny': 'ඤ',
    'mb': 'ඹ',
    'nd': 'ඳ',
    'ng': 'ඟ',
    'nk': 'ඞ',

    // ── Single consonants — uppercase = retroflex/alternate ──
    'k': 'ක',  'K': 'ක',
    'g': 'ග',  'G': 'ග',
    'c': 'ච',  'C': 'ච',
    'j': 'ජ',  'J': 'ජ',
    't': 'ත',  'T': 'ට',   // t=dental ත,  T=retroflex ට
    'd': 'ද',  'D': 'ඩ',   // d=dental ද,  D=retroflex ඩ
    'n': 'න',  'N': 'ණ',   // n=dental න,  N=retroflex ණ
    'p': 'ප',  'P': 'ප',
    'b': 'බ',  'B': 'බ',
    'm': 'ම',  'M': 'ම',
    'y': 'ය',  'Y': 'ය',
    'r': 'ර',  'R': 'ර',
    'l': 'ල',  'L': 'ළ',   // l=dental ල,  L=retroflex ළ
    'v': 'ව',  'V': 'ව',
    'w': 'ව',  'W': 'ව',
    's': 'ස',  'S': 'ෂ',   // s=dental ස,  S=retroflex ෂ
    'h': 'හ',  'H': 'හ',
    'f': 'ෆ',  'F': 'ෆ',
    'z': 'ස',  'Z': 'ස',
    'x': 'ක්ස', 'X': 'ක්ස',
    'q': 'ක',  'Q': 'ක',
  };

  // ─── Vowel Table ──────────────────────────────────────────────────────────
  /// Maps phoneme → [standaloneChar, diacriticChar]
  /// standalone : used when no consonant precedes (word start, after vowel)
  /// diacritic  : used after a consonant
  /// Special: 'a' diacritic = '' (inherent vowel — no mark in Sinhala script)
  static const Map<String, List<String>> vowelTable = {
    // ── Long vowels (uppercase or doubled) ──
    'aa': ['ආ', 'ා'],   'A': ['ආ', 'ා'],
    'ii': ['ඊ', 'ී'],   'I': ['ඊ', 'ී'],
    'uu': ['ඌ', 'ූ'],   'U': ['ඌ', 'ූ'],
    'ee': ['ඒ', 'ේ'],   'E': ['ඒ', 'ේ'],
    'oo': ['ඕ', 'ෝ'],   'O': ['ඕ', 'ෝ'],

    // ── Special vowels ──
    'ae':  ['ඇ', 'ැ'],
    'aE':  ['ඈ', 'ෑ'],
    'ai':  ['ඓ', 'ෛ'],
    'au':  ['ඖ', 'ෞ'],
    'aU':  ['ඖ', 'ෞ'],
    'ru':  ['ඍ', 'ෘ'],   // vowel ṛ (Sanskrit loanwords)

    // ── Short vowels ──
    'a': ['අ', ''],    // inherent: no diacritic added after consonant
    'i': ['ඉ', 'ි'],
    'u': ['උ', 'ු'],
    'e': ['එ', 'ෙ'],
    'o': ['ඔ', 'ො'],
  };

  // ─── Ordered key lists for greedy tokenization ────────────────────────────

  /// Vowel phonemes — longest first, so 'aa' is tried before 'a', etc.
  static const List<String> vowelKeys = [
    'aa', 'A', 'ii', 'I', 'uu', 'U', 'ee', 'E', 'oo', 'O',
    'aE', 'ae', 'aU', 'au', 'ai', 'ru',
    'a', 'i', 'u', 'e', 'o',
  ];

  /// Consonant phonemes — longest first.
  static const List<String> consonantKeys = [
    'ksh', 'ndr',
    'sh', 'ch', 'gh', 'kh', 'ph', 'bh', 'dh', 'th', 'Th', 'Dh',
    'nh', 'jh', 'ny', 'mb', 'nd', 'ng', 'nk',
    'k', 'K', 'g', 'G', 'c', 'C', 'j', 'J',
    't', 'T', 'd', 'D', 'n', 'N',
    'p', 'P', 'b', 'B', 'm', 'M',
    'y', 'Y', 'r', 'R', 'l', 'L',
    'v', 'V', 'w', 'W', 's', 'S',
    'h', 'H', 'f', 'F', 'z', 'Z',
    'x', 'X', 'q', 'Q',
  ];

  static bool isVowelKey(String s) => vowelTable.containsKey(s);
  static bool isConsonantKey(String s) => consonantTable.containsKey(s);
}

// ─── Extended Sinhala Word Dictionary ────────────────────────────────────────
/// Dictionary-first lookup gives instant correct results for common words.
/// Keys: phonetic English (lowercase).  Values: Sinhala unicode.
class SinhalaWordDictionary {
  SinhalaWordDictionary._();

  static const Map<String, String> words = {
    // ── Pronouns ──
    'mama':      'මම',
    'oya':       'ඔය',
    'oyaa':      'ඔයා',
    'api':       'අපි',
    'eyaa':      'එයා',
    'me':        'මේ',
    'eka':       'එක',

    // ── Greetings ──
    'ayubowan':  'ආයුබෝවන්',
    'bohoma':    'බොහොම',
    'sthuthi':   'ස්තුති',
    'isthuthi':  'ඉස්තුති',
    'thanksai':  'ස්තුතියි',
    'sorryi':    'සමාවෙයි',
    'sorry':     'සමාවෙන්න',
    'thanks':    'ස්තූතියි',

    // ── Questions ──
    'kohomada':  'කොහොමද',
    'kohoma':    'කොහොම',
    'kawda':     'කවුද',
    'mokakda':   'මොකක්ද',
    'koheida':   'කොහේද',
    'kawuruda':  'කවුරුද',
    'mokada':    'මොකද',
    'aiyoda':    'ඇයෝද',
    'eka mokda': 'ඒ මොකද',

    // ── Verbs ──
    'giya':      'ගිය',
    'enna':      'එන්න',
    'yanna':     'යන්න',
    'karana':    'කරන',
    'karanna':   'කරන්න',
    'bala':      'බල',
    'balanna':   'බලන්න',
    'denna':     'දෙන්න',
    'ganna':     'ගන්න',
    'kanna':     'කන්න',
    'bonna':     'බොන්න',
    'nindanna':  'නිදන්න',
    'hadanna':   'හදන්න',
    'liyanna':   'ලියන්න',
    'kiyanna':   'කියන්න',

    // ── Adjectives ──
    'honda':     'හොඳ',
    'hondai':    'හොඳයි',
    'naraka':    'නරක',
    'lassana':   'ලස්සන',
    'lokku':     'ලොකු',
    'podi':      'පොඩි',
    'niyama':    'නියම',
    'hadisi':    'හදිසි',

    // ── Yes / No ──
    'ow':        'ඔව්',
    'naa':       'නෑ',
    'nemei':     'නෙමෙයි',
    'beri':      'බෑ',
    'puluwan':   'පුළුවන්',
    'newei':     'නෙවෙයි',

    // ── Common nouns ──
    'gedara':    'ගෙදර',
    'gedi':      'ගෙදි',
    'iskola':    'ඉස්කෝල',
    'lamaya':    'ළමයා',
    'minissu':   'මිනිස්සු',
    'mamai':     'මාමයි',
    'amma':      'අම්මා',
    'thaththa':  'තාත්තා',
    'akka':      'අක්කා',
    'malli':     'මල්ලි',
    'nangi':     'නංගී',
    'aiya':      'අයියා',

    // ── Time ──
    'heta':      'හෙට',
    'iye':       'ඊයේ',
    'ada':       'අද',
    'dawasa':    'දවස',
    'awurudu':   'අවුරුදු',

    // ── Places ──
    'rata':      'රට',
    'srilanka':  'ශ්‍රී ලංකා',
    'colombo':   'කොළඹ',
    'lankawe':   'ලංකාවේ',
    'kandy':     'මහනුවර',

    // ── Emotions / Phrases ──
    'adare':     'ආදරේ',
    'love':      'ආදරය',
    'suba':      'සුභ',
    'sithuwili': 'සිතුවිලි',
    'nawa':      'නව',
    'gamanak':   'ගමනක්',

    // ── Common dative/accusative forms ──
    'mata':      'මට',
    'oyata':     'ඔයාට',

    // ── Popular names (lowercase input → correct Sinhala) ──
    'kasun':     'කසුන්',
    'nuwan':     'නුවන්',
    'dilshan':   'දිල්ශාන්',
    'sachini':   'සාචිනී',
    'chamara':   'චාමර',
    'tharaka':   'ථාරක',
    'sanjaya':   'සංජය',
    'kavya':     'කාව්‍යා',
    'prasad':    'ප්‍රසාද්',
    'madara':    'මදාරා',
    'nimasha':   'නිමාෂා',
    'thisara':   'තිසාර',
    'lahiru':    'ලහිරු',
    'ishara':    'ඉෂාර',
    'hiruni':    'හිරුනි',
    'amasha':    'අමාෂා',
    'udara':     'උදාර',
    'ishan':     'ඉෂාන්',

    // ── Haa / punctuation shortcuts ──
    'haa':       'හා',
  };

  /// Returns dictionary suggestions matching [prefix] (case-insensitive).
  static List<MapEntry<String, String>> getSuggestions(
    String prefix, {
    int limit = 5,
  }) {
    if (prefix.isEmpty) return [];
    final lower = prefix.toLowerCase();
    return words.entries
        .where((e) => e.key.startsWith(lower))
        .take(limit)
        .toList();
  }
}
