# 🎨 StickerBoard
### AI-Powered Custom Keyboard for Sri Lanka 🇱🇰

A full-featured Flutter mobile app with Sinhala phonetic typing, AI sticker creation, message rewriting, and emoji mixing — designed for Sri Lankan users.

---

## ✨ Features

| Feature | Status | Details |
|---|---|---|
| **Sinhala Phonetic Keyboard** | ✅ | Type English → get Sinhala unicode. "kohomada" → "කොහොමද" |
| **Word Prediction** | ✅ | 60+ word dictionary with prefix matching |
| **Integrated Express Panel** | ✅ | Integrated tab selector for Emojis, Stickers, Mixer, and AI Creator directly inside the keyboard! |
| **Live Emoji Kitchen Mixer** | ✅ | Combine two emojis live in the keyboard panel to copy/send hybrid stickers instantly! |
| **AI Custom Sticker Generator** | ✅ | Select photos or snap cameras inside the keyboard to remove backgrounds and auto-save transparent stickers. |
| **Dynamic Key Scaling** | ✅ | Dynamically calculated key sizes proportional to screen width to ensure zero overflows. |
| **Live Image Chat Rendering** | ✅ | Composed text bar and chat bubble render real transparent sticker images rather than raw text paths! |
| **Sticker Library** | ✅ | Grid view with categories, search, recent, and usage count |
| **AI Message Rewriter** | ✅ | Powered by Claude 3.5 Sonnet; rewrites in 4 tones: Formal / Casual / Funny / Savage |
| **Supabase Cloud Storage** | ✅ | Cloud sticker PNG storage integration |

---

## 🚀 Quick Start

### 1. Prerequisites

```bash
# Check Flutter version (need 3.x+)
flutter --version

# Install dependencies
flutter pub get
```

### 2. Configure API Keys

Open `lib/main.dart` and replace the placeholder constants:

```dart
const kRemoveBgApiKey  = 'YOUR_REMOVE_BG_API_KEY';   // https://www.remove.bg/api
const kClaudeApiKey    = 'YOUR_CLAUDE_API_KEY';        // https://console.anthropic.com
const kSupabaseUrl     = 'YOUR_SUPABASE_URL';          // https://supabase.com/dashboard
const kSupabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 3. Firebase Setup

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (creates google-services.json + GoogleService-Info.plist)
flutterfire configure --project=your-firebase-project-id
```

### 4. Add Fonts

Download these fonts and place in `assets/fonts/`:

| Font | Download |
|---|---|
| NotoSansSinhala-Regular.ttf | [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Sans+Sinhala) |
| NotoSansSinhala-Medium.ttf | ↑ |
| NotoSansSinhala-Bold.ttf | ↑ |
| Inter-Regular.ttf | [Google Fonts](https://fonts.google.com/specimen/Inter) |
| Inter-Medium.ttf | ↑ |
| Inter-SemiBold.ttf | ↑ |
| Inter-Bold.ttf | ↑ |

> **Tip**: The app uses `google_fonts` as a fallback for Inter, but Noto Sans Sinhala must be bundled locally.

### 5. Supabase Database Setup

Run this SQL in your Supabase SQL editor:

```sql
-- Sticker library table
CREATE TABLE sticker_library (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL,
  name        TEXT NOT NULL,
  local_path  TEXT,
  remote_url  TEXT,
  category    TEXT NOT NULL DEFAULT 'custom',
  tags        TEXT[] DEFAULT '{}',
  use_count   INTEGER DEFAULT 0,
  last_used_at TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Row-level security
ALTER TABLE sticker_library ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own stickers"
  ON sticker_library
  FOR ALL
  USING (auth.uid() = user_id);

-- Storage bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('stickers', 'stickers', true);

-- Storage policy
CREATE POLICY "Authenticated upload stickers"
  ON storage.objects
  FOR INSERT
  WITH CHECK (bucket_id = 'stickers' AND auth.role() = 'authenticated');

CREATE POLICY "Public read stickers"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'stickers');

-- Use count increment function
CREATE OR REPLACE FUNCTION increment_use_count(sticker_id UUID)
RETURNS INTEGER AS $$
  UPDATE sticker_library
  SET use_count = use_count + 1
  WHERE id = sticker_id
  RETURNING use_count;
$$ LANGUAGE sql;
```

### 6. Run the App

```bash
# Run on connected device/simulator
flutter run

# Run on specific device
flutter run -d <device-id>

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    # Entry point, Firebase + Supabase init, router
├── theme/
│   └── app_theme.dart           # Dark theme, amber accent, Sinhala font
├── screens/
│   ├── onboarding_screen.dart   # 4-page animated onboarding
│   ├── home_screen.dart         # Main dashboard with 4-tab nav
│   ├── keyboard_screen.dart     # Sinhala keyboard demo
│   ├── sticker_library_screen.dart # Full sticker browser
│   ├── image_to_sticker_screen.dart # AI background removal flow
│   ├── message_rewriter_screen.dart # Claude AI message rewriter
│   ├── emoji_mixer_screen.dart  # Google Emoji Kitchen
│   └── settings_screen.dart    # API keys, preferences
├── keyboard/
│   ├── keyboard_view.dart       # QWERTY keyboard with Sinhala mode
│   └── emoji_row.dart           # Horizontal emoji bar
├── sinhala/
│   ├── phonetic_map.dart        # Full phoneme → unicode mapping
│   └── word_predictor.dart      # Transliteration engine + dictionary
├── stickers/
│   └── sticker_grid.dart        # Reusable animated sticker grid
├── ai/
│   ├── background_remover.dart  # Remove.bg API service
│   └── message_rewriter.dart    # Claude API service (4 tones)
├── services/
│   ├── firebase_service.dart    # Firebase auth + Firestore
│   ├── supabase_service.dart    # Supabase storage + DB
│   └── emoji_kitchen_service.dart # Google Emoji Kitchen
└── models/
    └── sticker.dart             # Sticker model with JSON serialization
```

---

## 🔤 Sinhala Phonetic Examples

| Type (English) | Output (Sinhala) |
|---|---|
| mama | මම |
| oya | ඔය |
| kohomada | කොහොමද |
| ayubowan | ආයුබෝවන් |
| srilanka | ශ්‍රී ලංකා |
| bohoma sthuthi | බොහොම ස්තුති |
| honda | හොඳ |
| adare | ආදරේ |

---

## 🤖 AI Message Rewriter Tones

| Tone | Description | Example Output |
|---|---|---|
| 👔 **Formal** | Professional, polite | "Dear colleague, I kindly request..." |
| 😊 **Casual** | Friendly, warm | "Hey! Just checking in 😊" |
| 😂 **Funny** | Hilarious, Sri Lankan refs | "bro... anyway send help 💀" |
| 🔥 **Savage** | Bold, no-nonsense | "I need it. Today. Full stop. 🔥" |

---

## 🛠️ Dependencies

- **Flutter 3.x** + Dart 3.x
- **go_router** – Declarative navigation
- **flutter_animate** – Smooth animations
- **image_picker** – Camera + gallery
- **dio** – HTTP client for APIs
- **firebase_core + auth + firestore** – Backend
- **supabase_flutter** – Sticker storage
- **google_fonts** – Inter typography
- **flutter_staggered_grid_view** – Sticker grid layout
- **uuid** – Unique sticker IDs
- **path_provider** – Local file storage

---

## 🌺 Sri Lanka Specific

- **Noto Sans Sinhala** font for authentic rendering
- 60+ common Sinhala words in prediction dictionary
- Sri Lanka 🇱🇰 emoji category in sticker library
- Claude AI system prompts reference Sri Lankan context
- ආයුබෝවන් (Ayubowan) greeting on home screen

---

## 📄 License

MIT License — Free to use, modify, and distribute.
