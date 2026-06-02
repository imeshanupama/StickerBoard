import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Service wrapper for the Remove.bg API.
/// https://www.remove.bg/api
class BackgroundRemover {
  BackgroundRemover._();

  static const String _apiEndpoint = 'https://api.remove.bg/v1.0/removebg';
  static const String _apiKey      = 'YOUR_REMOVE_BG_API_KEY'; // override via main.dart constant

  static final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
  ));

  /// Removes background from [imageFile] and returns the result as bytes.
  ///
  /// [apiKey] overrides the default key.
  /// [size] can be 'preview', 'full', or 'auto'.
  static Future<Uint8List> removeBackground({
    required File imageFile,
    String apiKey = _apiKey,
    String size = 'auto',
  }) async {
    final formData = FormData.fromMap({
      'image_file': await MultipartFile.fromFile(
        imageFile.path,
        filename: p.basename(imageFile.path),
      ),
      'size': size,
    });

    final response = await _dio.post<Uint8List>(
      _apiEndpoint,
      data: formData,
      options: Options(
        headers: {'X-Api-Key': apiKey},
        responseType: ResponseType.bytes,
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      return response.data!;
    }

    throw BackgroundRemovalException(
      'Remove.bg API error: ${response.statusCode} – ${response.statusMessage}',
    );
  }

  /// Removes background and saves result to the app's documents directory.
  /// Returns the path to the saved transparent PNG.
  static Future<String> removeAndSave({
    required File imageFile,
    required String fileName,
    String apiKey = _apiKey,
  }) async {
    final resultBytes = await removeBackground(
      imageFile: imageFile,
      apiKey: apiKey,
    );

    final docsDir = await getApplicationDocumentsDirectory();
    final stickersDir = Directory(p.join(docsDir.path, 'stickers'));
    if (!await stickersDir.exists()) {
      await stickersDir.create(recursive: true);
    }

    final outFile = File(p.join(stickersDir.path, '$fileName.png'));
    await outFile.writeAsBytes(resultBytes);
    return outFile.path;
  }

  /// Checks available credits on the account.
  static Future<Map<String, dynamic>> checkCredits({String apiKey = _apiKey}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://api.remove.bg/v1.0/account',
      options: Options(headers: {'X-Api-Key': apiKey}),
    );
    return response.data ?? {};
  }
}

class BackgroundRemovalException implements Exception {
  final String message;
  const BackgroundRemovalException(this.message);

  @override
  String toString() => 'BackgroundRemovalException: $message';
}
