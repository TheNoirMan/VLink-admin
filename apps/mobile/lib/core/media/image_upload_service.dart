import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

final imageUploadServiceProvider = Provider<ImageUploadService>(
  (ref) => ImageUploadService(),
);

class CompressedPhoto {
  const CompressedPhoto({required this.bytes, required this.previewName});

  final Uint8List bytes;
  final String previewName;
}

/// Picks, compresses (<= 500 KB), and uploads photos to Supabase Storage (Spec §6.8).
class ImageUploadService {
  final ImagePicker _picker = ImagePicker();
  final Random _random = Random.secure();

  static const int maxPhotoBytes = 500 * 1024;
  static const int maxDocBytes = 1024 * 1024;

  Future<Result<CompressedPhoto?>> pickAndCompress({
    required ImageSource source,
    int maxBytes = maxPhotoBytes,
  }) async {
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return const Ok(null);

      var quality = 70;
      Uint8List? compressed = await FlutterImageCompress.compressWithFile(
        picked.path,
        minWidth: 1280,
        minHeight: 1280,
        quality: quality,
        format: CompressFormat.jpeg,
      );

      for (final nextQuality in [50, 35, 25]) {
        if (compressed == null || compressed.lengthInBytes <= maxBytes) break;
        quality = nextQuality;
        compressed = await FlutterImageCompress.compressWithList(
          compressed,
          minWidth: quality <= 35 ? 900 : 1024,
          minHeight: quality <= 35 ? 900 : 1024,
          quality: quality,
          format: CompressFormat.jpeg,
        );
      }

      if (compressed == null || compressed.lengthInBytes > maxBytes) {
        return const Err(AppError(code: 'photo_too_large'));
      }

      return Ok(CompressedPhoto(bytes: compressed, previewName: picked.name));
    } catch (error) {
      return Err(AppError(code: 'upload_failed', detail: error.toString()));
    }
  }

  /// Uploads [bytes] to `<bucket>/<uid>/<id>.<ext>` and returns the object path.
  Future<Result<String>> uploadBytes({
    required SupabaseClient client,
    required String bucket,
    required String userId,
    required Uint8List bytes,
    String extension = 'jpg',
    String contentType = 'image/jpeg',
  }) async {
    try {
      final suffix = List.generate(
        8,
        (_) => _random.nextInt(16).toRadixString(16),
      ).join();
      final objectPath =
          '$userId/${DateTime.now().millisecondsSinceEpoch}-$suffix.$extension';
      await client.storage
          .from(bucket)
          .uploadBinary(
            objectPath,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );
      return Ok(objectPath);
    } catch (error) {
      return Err(AppError(code: 'upload_failed', detail: error.toString()));
    }
  }
}
