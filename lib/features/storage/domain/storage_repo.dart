import 'dart:typed_data';

abstract class StorageRepo {
  // Upload profile pictures
  Future<String?> uploadProfileImageMobile(String path, String fileName);
  Future<String?> uploadProfileImageWeb(Uint8List bytes, String fileName);

  // Upload post images
  Future<String?> uploadPostImageMobile(String path, String fileName);
  Future<String?> uploadPostImageWeb(Uint8List bytes, String fileName);
}