import 'package:dio/dio.dart';

/// Uploads files to Cloudinary using the unsigned upload preset.
///
/// This is a copy of the driver-side `CloudinaryService`
/// (lib/features/driver/driver_profile/data/services/cloudinary_service.dart)
/// with an added [uploadAudio] variant, placed under core so rider-side
/// features (e.g. the safety voice recording) can reuse the exact same
/// upload pattern without modifying anything under lib/features/driver/**.
///
/// IMPORTANT: `resource_type` is a URL path segment (`/image/upload`,
/// `/raw/upload`, `/auto/upload`) — NOT a form field. Sending it in the body
/// breaks unsigned uploads. The unsigned request body must be just
/// { file, upload_preset }.
class CloudinaryService {
  static const String _cloudName = 'dmsfxoble';
  static const String _uploadPreset = 'za2zo2a_uploads';

  static String _endpoint(String resourceType) =>
      'https://api.cloudinary.com/v1_1/$_cloudName/$resourceType/upload';

  /// [resourceType] is the URL segment: 'image', 'raw', 'video' or 'auto'.
  static Future<String> uploadFile({
    required String filePath,
    required String resourceType,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'upload_preset': _uploadPreset,
    });

    final dio = Dio();
    try {
      final response = await dio.post(
        _endpoint(resourceType),
        data: formData,
        onSendProgress: onProgress,
      );
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data['secure_url'] != null) {
        return data['secure_url'] as String;
      }
      throw Exception(
        'Cloudinary upload failed (${response.statusCode}): '
        '${_errorMessage(data)}',
      );
    } on DioException catch (e) {
      // Surface Cloudinary's exact error (e.g. "Upload preset not found")
      // instead of a generic network message, so failures are debuggable.
      final msg = _errorMessage(e.response?.data) ?? e.message ?? 'network error';
      throw Exception('Cloudinary upload failed: $msg');
    }
  }

  static String? _errorMessage(dynamic data) {
    if (data is Map && data['error'] is Map) {
      return (data['error'] as Map)['message']?.toString();
    }
    if (data == null) return null;
    return data.toString();
  }

  static Future<String> uploadImage({
    required String filePath,
    void Function(int, int)? onProgress,
  }) {
    return uploadFile(
      filePath: filePath,
      resourceType: 'image',
      onProgress: onProgress,
    );
  }

  /// PDFs and other non-image files. `auto` lets Cloudinary detect the type.
  static Future<String> uploadPdf({
    required String filePath,
    void Function(int, int)? onProgress,
  }) {
    return uploadFile(
      filePath: filePath,
      resourceType: 'auto',
      onProgress: onProgress,
    );
  }

  /// Audio files (e.g. a safety voice recording). Cloudinary files audio
  /// under the 'video' resource type — 'raw' would upload the bytes but skip
  /// duration/format metadata and transformations.
  static Future<String> uploadAudio({
    required String filePath,
    void Function(int, int)? onProgress,
  }) {
    return uploadFile(
      filePath: filePath,
      resourceType: 'video',
      onProgress: onProgress,
    );
  }
}
