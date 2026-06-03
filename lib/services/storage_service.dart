import 'dart:typed_data';

import 'package:find_pet/config/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  StorageService(this._client);

  final SupabaseClient _client;

  Future<String> _uploadImage({
    required String path,
    Uint8List? bytes,
  }) async {
    if (!AppConstants.hasSupabaseConfigured) {
      throw Exception(
        'Configura SUPABASE_URL y SUPABASE_ANON_KEY en lib/config/app_constants.dart',
      );
    }

    final Uint8List data;
    if (bytes != null) {
      data = bytes;
    } else {
      throw Exception('No image data provided');
    }

    await _client.storage.from(AppConstants.supabaseImagesBucket).uploadBinary(
          path,
          data,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
          ),
        );

    return _client.storage.from(AppConstants.supabaseImagesBucket).getPublicUrl(path);
  }

  Future<String> uploadMascotaImagen({
    required String fileName,
    Uint8List? bytes,
  }) async {
    return _uploadImage(
      path: 'mascotas/$fileName',
      bytes: bytes,
    );
  }

  Future<String> uploadChatImagen({
    required String fileName,
    Uint8List? bytes,
  }) async {
    return _uploadImage(
      path: 'chat_images/$fileName',
      bytes: bytes,
    );
  }

  Future<String> uploadProfileImage({
    required String fileName,
    Uint8List? bytes,
  }) async {
    return _uploadImage(
      path: 'profile_images/$fileName',
      bytes: bytes,
    );
  }
}
