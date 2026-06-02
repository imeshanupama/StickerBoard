import 'package:uuid/uuid.dart';

enum StickerCategory {
  custom,
  recent,
  expressions,
  greetings,
  nature,
  food,
  sports,
  srilanka,
}

extension StickerCategoryExt on StickerCategory {
  String get displayName {
    switch (this) {
      case StickerCategory.custom:     return 'My Stickers';
      case StickerCategory.recent:     return 'Recently Used';
      case StickerCategory.expressions:return 'Expressions';
      case StickerCategory.greetings:  return 'Greetings';
      case StickerCategory.nature:     return 'Nature';
      case StickerCategory.food:       return 'Food';
      case StickerCategory.sports:     return 'Sports';
      case StickerCategory.srilanka:   return 'Sri Lanka 🇱🇰';
    }
  }

  String get emoji {
    switch (this) {
      case StickerCategory.custom:      return '🖼️';
      case StickerCategory.recent:      return '🕐';
      case StickerCategory.expressions: return '😄';
      case StickerCategory.greetings:   return '👋';
      case StickerCategory.nature:      return '🌿';
      case StickerCategory.food:        return '🍛';
      case StickerCategory.sports:      return '🏏';
      case StickerCategory.srilanka:    return '🇱🇰';
    }
  }
}

class Sticker {
  final String id;
  final String name;
  final String? localPath;      // path on device
  final String? remoteUrl;      // Supabase/Firebase URL
  final StickerCategory category;
  final List<String> tags;
  final DateTime createdAt;
  DateTime? lastUsedAt;
  int useCount;

  Sticker({
    String? id,
    required this.name,
    this.localPath,
    this.remoteUrl,
    this.category = StickerCategory.custom,
    List<String>? tags,
    DateTime? createdAt,
    this.lastUsedAt,
    this.useCount = 0,
  })  : id = id ?? const Uuid().v4(),
        tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now();

  // ─── Serialization ───────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'localPath': localPath,
        'remoteUrl': remoteUrl,
        'category': category.name,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'lastUsedAt': lastUsedAt?.toIso8601String(),
        'useCount': useCount,
      };

  factory Sticker.fromJson(Map<String, dynamic> json) => Sticker(
        id: json['id'] as String,
        name: json['name'] as String,
        localPath: json['localPath'] as String?,
        remoteUrl: json['remoteUrl'] as String?,
        category: StickerCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => StickerCategory.custom,
        ),
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        lastUsedAt: json['lastUsedAt'] != null
            ? DateTime.parse(json['lastUsedAt'] as String)
            : null,
        useCount: json['useCount'] as int? ?? 0,
      );

  Sticker copyWith({
    String? name,
    String? localPath,
    String? remoteUrl,
    StickerCategory? category,
    List<String>? tags,
    DateTime? lastUsedAt,
    int? useCount,
  }) =>
      Sticker(
        id: id,
        name: name ?? this.name,
        localPath: localPath ?? this.localPath,
        remoteUrl: remoteUrl ?? this.remoteUrl,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        createdAt: createdAt,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
        useCount: useCount ?? this.useCount,
      );

  void markUsed() {
    lastUsedAt = DateTime.now();
    useCount++;
  }

  @override
  String toString() => 'Sticker($id, $name, $category)';
}
