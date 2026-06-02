// Firebase service stub — Firebase packages are commented out in pubspec.yaml
// to avoid the BoringSSL-GRPC / -G flag linker error on iOS simulator.
//
// To re-enable Firebase:
//  1. Uncomment firebase_* lines in pubspec.yaml
//  2. Run: flutterfire configure --project=YOUR_PROJECT_ID
//  3. Run: flutter pub get
//  4. Remove this stub and restore the real implementation
//
// All stubs return null / empty safely so the app runs without Firebase.

class FirebaseService {
  FirebaseService._();

  // ── Auth stubs ────────────────────────────────────────────────────────────
  static Future<void> initFirebase() async {}
  static String? get currentUserId => null;
  static bool get isSignedIn => false;

  static Future<bool> signInAnonymously() async => false;
  static Future<bool> signInWithEmail(String email, String password) async => false;
  static Future<bool> createAccount(String email, String password) async => false;
  static Future<void> signOut() async {}

  // ── Firestore stubs ───────────────────────────────────────────────────────
  static Future<void> saveUserData(Map<String, dynamic> data) async {}
  static Future<Map<String, dynamic>?> getUserData() async => null;

  static Future<void> saveSticker(Map<String, dynamic> sticker) async {}
  static Future<List<Map<String, dynamic>>> getStickers() async => [];
  static Future<void> deleteSticker(String stickerId) async {}
  static Future<void> incrementStickerUse(String stickerId) async {}

  static Future<void> saveRewrite(Map<String, dynamic> rewrite) async {}
  static Future<List<Map<String, dynamic>>> getRewriteHistory() async => [];
}
