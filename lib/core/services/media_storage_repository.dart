import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../config/supabase_config.dart';

/// Exception thrown when uploading or resolving a file in cloud media storage fails.
class MediaStorageException implements Exception {
  final String message;

  const MediaStorageException(this.message);

  @override
  String toString() => message;
}

/// Thrown when remote cloud storage credentials are not yet configured.
class MediaStorageNotConfiguredException extends MediaStorageException {
  const MediaStorageNotConfiguredException([
    super.message =
        'Supabase Storage is not configured yet. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
  ]);
}

/// Contract for uploading binary media files (e.g. profile avatars) to cloud storage.
abstract interface class MediaStorageRepository {
  /// Uploads [bytes] for [uid] and returns the publicly accessible HTTPS URL.
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List bytes,
    String fileName = 'avatar.jpg',
  });

  /// Builds the public download URL for a stored [objectPath].
  String getPublicAvatarUrl(String objectPath);
}

/// [MediaStorageRepository] implementation backed by Supabase Storage REST API and [Dio].
class SupabaseMediaStorageRepository implements MediaStorageRepository {
  final Dio _dio;
  final String _baseUrl;
  final String _anonKey;
  final String _bucket;

  SupabaseMediaStorageRepository({
    Dio? dio,
    String? baseUrl,
    String? anonKey,
    String? bucket,
  })  : _baseUrl = _normalizeBaseUrl(baseUrl ?? SupabaseConfig.supabaseUrl),
        _anonKey = (anonKey ?? SupabaseConfig.supabaseAnonKey).trim(),
        _bucket = bucket ?? SupabaseConfig.avatarsBucket,
        _dio = dio ?? _createDio(
          baseUrl: _normalizeBaseUrl(baseUrl ?? SupabaseConfig.supabaseUrl),
          anonKey: (anonKey ?? SupabaseConfig.supabaseAnonKey).trim(),
        );

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static Dio _createDio({
    required String baseUrl,
    required String anonKey,
  }) {
    final client = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (anonKey.isNotEmpty) {
            options.headers['apikey'] = anonKey;
            options.headers['Authorization'] = 'Bearer $anonKey';
          }
          handler.next(options);
        },
      ),
    );
    return client;
  }

  bool get isConfigured =>
      _baseUrl.startsWith('https://') && _anonKey.isNotEmpty;

  @override
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List bytes,
    String fileName = 'avatar.jpg',
  }) async {
    if (!isConfigured) {
      throw const MediaStorageNotConfiguredException();
    }

    final ext = _extractExtension(fileName);
    final contentType = _mimeTypeForExtension(ext);
    final objectPath =
        '$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

    try {
      final response = await _dio.post<dynamic>(
        '$_baseUrl/storage/v1/object/$_bucket/$objectPath',
        data: bytes,
        options: Options(
          headers: {
            'Content-Type': contentType,
            'x-upsert': 'true',
          },
        ),
      );

      final code = response.statusCode ?? 500;
      if (code < 200 || code >= 300) {
        throw MediaStorageException(
          'Cloud upload failed with HTTP status $code.',
        );
      }

      return getPublicAvatarUrl(objectPath);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final serverMessage = e.response?.data?.toString();
      throw MediaStorageException(
        status != null
            ? 'Supabase upload failed (HTTP $status): ${serverMessage ?? e.message}'
            : 'Network error uploading photo: ${e.message}',
      );
    } catch (e) {
      if (e is MediaStorageException) rethrow;
      throw MediaStorageException('Unexpected upload error: $e');
    }
  }

  @override
  String getPublicAvatarUrl(String objectPath) {
    final normalizedPath =
        objectPath.startsWith('/') ? objectPath.substring(1) : objectPath;
    return '$_baseUrl/storage/v1/object/public/$_bucket/$normalizedPath';
  }

  String _extractExtension(String fileName) {
    final lower = fileName.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    if (lower.endsWith('.gif')) return 'gif';
    return 'jpg';
  }

  String _mimeTypeForExtension(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
