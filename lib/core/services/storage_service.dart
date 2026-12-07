import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Shared Firebase Storage upload/replace helper (web + mobile safe).
class StorageService {
  StorageService._();

  static SettableMetadata _metadata(String contentType) {
    return SettableMetadata(
      contentType: contentType,
      cacheControl: 'public,max-age=3600',
      // Helps browsers treat the object as an inline image on web.
      contentDisposition: 'inline',
      customMetadata: {
        'uploaded_from': kIsWeb ? 'admin_web' : 'admin_native',
      },
    );
  }

  static Future<String> uploadBytes({
    required String folder,
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = FirebaseStorage.instance.ref().child('$folder/$safeName');
    final task = await ref.putData(bytes, _metadata(contentType));
    return task.ref.getDownloadURL();
  }

  static Future<String> replaceBytes({
    required String folder,
    required Uint8List bytes,
    required String fileName,
    String? oldUrl,
    String contentType = 'image/jpeg',
  }) async {
    if (oldUrl != null && oldUrl.trim().isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(oldUrl.trim()).delete();
      } catch (_) {
        // Ignore if previous URL is external or already removed.
      }
    }
    return uploadBytes(
      folder: folder,
      bytes: bytes,
      fileName: fileName,
      contentType: contentType,
    );
  }
}
